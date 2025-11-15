import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/wallets_services/walletservice.dart';
import 'package:ratel_wallet/bridge_definition.dart';
import 'package:ratel_wallet/bridge_generated.dart';
import 'package:ratel_wallet/main.dart' show api;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:bdk_flutter/bdk_flutter.dart';

class SendBitcoinScreen extends StatefulWidget {
  final WalletData wallet;
  final bool isSilentEnabled;
  final bool isDarkMode;
  const SendBitcoinScreen({
    super.key,
    required this.wallet,
    required this.isSilentEnabled,
    required this.isDarkMode,
  });

  @override
  State<SendBitcoinScreen> createState() => _SendBitcoinScreenState();
}

class _SendBitcoinScreenState extends State<SendBitcoinScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _recipientAddressController =
      TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  bool isOnline = true;
  bool isScanning = false;
  bool isTransactionPending = false;
  bool isBroadcasting = false;
  List<ScanResult> discoveredDevices = [];
  BluetoothDevice? connectedDevice;
  String? receivedAddress;
  String? pendingSignedPsbtBase64;
  String? pendingTxid;

  static const String serviceUuid = "6E400001-B5A3-F393-E0A9-E50E24DCCA9E";
  static const String addressCharacteristicUuid =
      "6E400002-B5A3-F393-E0A9-E50E24DCCA9E";

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  late final SpWallet _walletService;

  @override
  void initState() {
    super.initState();
    _walletService = SpWallet(api);
    _checkConnectivity();
    _initConnectivityListener();
    _checkPendingTransactions();
  }

  @override
  void dispose() {
    if (isScanning) stopScanning();
    _connectivitySubscription?.cancel();
    _scanSubscription?.cancel();
    _amountController.dispose();
    _recipientAddressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _checkConnectivity() async {
    try {
      final result = await Connectivity().checkConnectivity();
      setState(() {
        isOnline = result != ConnectivityResult.none;
      });
    } catch (e) {
      print('Connectivity check error: $e');
      setState(() => isOnline = false);
    }
  }

  void _initConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      if (mounted) {
        final isConnected = results.any(
          (result) => result != ConnectivityResult.none,
        );
        setState(() {
          isOnline = isConnected;
        });
        if (isConnected && pendingSignedPsbtBase64 != null) {
          _broadcastPendingPsbt();
        }
      }
    });
  }

  Future<void> _checkPendingTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final storedPsbt = prefs.getString('pending_signed_psbt_base64');
    if (storedPsbt != null) {
      setState(() {
        pendingSignedPsbtBase64 = storedPsbt;
        isTransactionPending = true;
      });
      if (isOnline) _broadcastPendingPsbt();
    }
  }

  Future<void> _storePendingSignedPsbt(String psbtBase64) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pending_signed_psbt_base64', psbtBase64);
    setState(() {
      pendingSignedPsbtBase64 = psbtBase64;
      isTransactionPending = true;
    });
    _showSnackbar(
      'Transaction signed offline. Will broadcast automatically when online.',
    );
  }

  Future<void> _clearPendingPsbt() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('pending_signed_psbt_base64');
    setState(() {
      pendingSignedPsbtBase64 = null;
      isTransactionPending = false;
    });
  }

  Future<void> _broadcastPendingPsbt() async {
    if (pendingSignedPsbtBase64 == null || isBroadcasting) return;

    setState(() => isBroadcasting = true);
    try {
      _showSnackbar("Broadcasting pending transaction...");

      final network = widget.isSilentEnabled
          ? Network.Testnet
          : Network.Bitcoin;
      final blockchain = await _walletService.initBlockchain(network);

      final signedPsbt = await PartiallySignedTransaction(
        psbtBase64: pendingSignedPsbtBase64!,
      );

      final signedTx = await signedPsbt.extractTx();
      final txid = await signedTx.txid();

      await blockchain.broadcast(signedTx);
      await _clearPendingPsbt();

      setState(() => pendingTxid = txid);
      _showSnackbar(
        "Transaction broadcasted! TXID: ${txid.substring(0, 12)}...",
      );
      print("✅ Broadcast successful: $txid");
    } catch (e) {
      _showSnackbar("Broadcast error: $e", isError: true);
      print("❌ Broadcast failed: $e");
    } finally {
      setState(() => isBroadcasting = false);
    }
  }

  Future<Map<String, dynamic>> _sendOnlineTransaction({
    required String recipientAddress,
    required int amountInSats,
  }) async {
    final network = widget.isSilentEnabled ? Network.Testnet : Network.Bitcoin;
    final preview = await _walletService.previewTransaction(
      userMnemonic: widget.wallet.mnemonic ?? '',
      recipientAddress: recipientAddress,
      amountInSats: amountInSats,
      network: network,
    );

    final confirm = await _walletService.confirmTransaction(
      psbt: preview['psbt'],
      wallet: preview['wallet'],
      blockchain: preview['blockchain'],
    );

    return {...confirm, 'fee': preview['fee'], 'amount': preview['amount']};
  }

  Future<String> _signAndSerializePsbtOffline({
    required String recipientAddress,
    required int amountInSats,
  }) async {
    try {
      final network = widget.isSilentEnabled
          ? Network.Testnet
          : Network.Bitcoin;

      final preview = await _walletService.previewTransaction(
        userMnemonic: widget.wallet.mnemonic ?? '',
        recipientAddress: recipientAddress,
        amountInSats: amountInSats,
        network: network,
      );

      final wallet = preview['wallet'] as Wallet;
      final psbt = preview['psbt'] as PartiallySignedTransaction;
      final signedPsbt = await wallet.sign(psbt: psbt);

      final psbtBase64 = await signedPsbt.serialize();
      print('✅ PSBT signed and serialized offline');
      return psbtBase64;
    } catch (e) {
      if (e.toString().contains('connection') ||
          e.toString().contains('network')) {
        throw Exception(
          'Wallet sync required. Please sync your wallet online first.',
        );
      }
      rethrow;
    }
  }

  bool _isValidBitcoinAddress(String address) {
    final trimmed = address.trim();
    return trimmed.startsWith('1') ||
        trimmed.startsWith('3') ||
        trimmed.startsWith('bc1') ||
        trimmed.startsWith('tb1') ||
        trimmed.startsWith('bc1p') ||
        trimmed.startsWith('tb1p');
  }

  Future<void> _sendTransaction() async {
    final amountStr = _amountController.text;
    final address = _recipientAddressController.text.trim();

    if (amountStr.isEmpty || address.isEmpty) {
      _showSnackbar('Please enter amount and recipient address', isError: true);
      return;
    }

    if (!_isValidBitcoinAddress(address)) {
      _showSnackbar('Invalid Bitcoin address format', isError: true);
      return;
    }

    final amount = double.tryParse(amountStr);
    if (amount == null || amount <= 0) {
      _showSnackbar('Invalid amount', isError: true);
      return;
    }

    final amountInSats = (amount * 100000000).round();
    setState(() => isTransactionPending = true);

    try {
      if (isOnline) {
        final result = await _sendOnlineTransaction(
          recipientAddress: address,
          amountInSats: amountInSats,
        );
        if (result.containsKey('txid')) {
          _showSnackbar('Transaction sent! TXID: ${result['txid']}');
          _clearForm();
        } else {
          _showSnackbar(
            'Send failed: ${result['error'] ?? 'Unknown error'}',
            isError: true,
          );
        }
      } else {
        final signedPsbtBase64 = await _signAndSerializePsbtOffline(
          recipientAddress: address,
          amountInSats: amountInSats,
        );
        await _storePendingSignedPsbt(signedPsbtBase64);
      }
    } catch (e) {
      _showSnackbar('Transaction error: $e', isError: true);
    } finally {
      setState(() => isTransactionPending = false);
    }
  }

  void _clearForm() {
    _amountController.clear();
    _recipientAddressController.clear();
    _noteController.clear();
  }

  void _showSnackbar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Bluetooth scanning
  Future<void> startScanning() async {
    try {
      if (await FlutterBluePlus.isSupported == false) {
        _showSnackbar("Bluetooth not supported", isError: true);
        return;
      }

      await FlutterBluePlus.turnOn();
      setState(() {
        isScanning = true;
        discoveredDevices.clear();
        receivedAddress = null;
      });

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        if (mounted) {
          setState(() {
            discoveredDevices = results.where((result) {
              final adv = result.advertisementData;
              final name = adv.advName;
              return (name.isNotEmpty && name.startsWith("BTC:")) ||
                  adv.manufacturerData.isNotEmpty ||
                  adv.serviceUuids.any(
                    (uuid) =>
                        uuid.toString().toUpperCase() ==
                        serviceUuid.toUpperCase(),
                  );
            }).toList();
          });
        }
      });

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 10),
        withServices: [Guid(serviceUuid)],
      );

      _showSnackbar("Scanning for recipient addresses...");
      Future.delayed(const Duration(seconds: 10), () {
        if (isScanning) stopScanning();
      });
    } catch (e) {
      _showSnackbar("Scan failed: $e", isError: true);
      setState(() => isScanning = false);
    }
  }

  Future<void> stopScanning() async {
    await FlutterBluePlus.stopScan();
    _scanSubscription?.cancel();
    setState(() => isScanning = false);
  }

  Future<void> connectToDevice(ScanResult result) async {
    try {
      _showSnackbar("Connecting to device...");
      final device = result.device;
      await device.connect(timeout: const Duration(seconds: 5));
      setState(() => connectedDevice = device);

      final advData = result.advertisementData;
      String extractedAddress = '';

      if (advData.manufacturerData.isNotEmpty) {
        final data = advData.manufacturerData.values.first;
        final addrData = utf8.decode(data);
        if (addrData.startsWith("BTC:")) {
          extractedAddress = addrData.substring(4).split('|')[0];
        } else {
          extractedAddress = addrData;
        }
      } else if (advData.advName.isNotEmpty &&
          advData.advName.startsWith("BTC:")) {
        extractedAddress = advData.advName.substring(4);
      }

      if (extractedAddress.isEmpty) {
        try {
          final services = await device.discoverServices();
          for (var s in services) {
            if (s.uuid.toString().toUpperCase() == serviceUuid.toUpperCase()) {
              for (var c in s.characteristics) {
                if (c.uuid.toString().toUpperCase() ==
                    addressCharacteristicUuid.toUpperCase()) {
                  final val = await c.read();
                  extractedAddress = utf8.decode(val);
                  break;
                }
              }
            }
          }
        } catch (e) {
          print('Characteristic read error: $e');
        }
      }

      await device.disconnect();
      setState(() => connectedDevice = null);

      if (extractedAddress.isNotEmpty) {
        setState(() {
          receivedAddress = extractedAddress;
          _recipientAddressController.text = extractedAddress;
        });
        _showSnackbar("✓ Address received via Bluetooth!");
        if (isScanning) stopScanning();
      } else {
        _showSnackbar("Could not extract address from device", isError: true);
      }
    } catch (e) {
      _showSnackbar("Connection failed: $e", isError: true);
      print("❌ Connection error: $e");
      if (connectedDevice != null) {
        try {
          await connectedDevice!.disconnect();
        } catch (_) {}
        setState(() => connectedDevice = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Send Bitcoin',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: kBtcColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
      ),
      backgroundColor: widget.isDarkMode ? kblackcolor : kdarkblackcolor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Connectivity Status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isOnline
                    ? Colors.green.withOpacity(0.2)
                    : Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: isOnline ? Colors.green : Colors.red),
              ),
              child: Row(
                children: [
                  Icon(
                    isOnline ? Icons.wifi : Icons.wifi_off,
                    color: isOnline ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isOnline
                          ? 'Online - Sending immediately'
                          : 'Offline - Will broadcast later',
                      style: TextStyle(
                        color: kwhitecolor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Pending Transaction Indicator
            if (pendingSignedPsbtBase64 != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: customContainer(
                  70,
                  size.width * 0.9,
                  BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.orange, width: 2),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.pending_actions,
                              color: Colors.orange,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Offline transaction signed',
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isOnline
                              ? 'Broadcasting to network...'
                              : 'Will broadcast automatically when online',
                          style: TextStyle(
                            color: Colors.orange.shade200,
                            fontSize: 12,
                          ),
                        ),
                        if (pendingTxid != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'TXID: ${pendingTxid!.substring(0, 16)}...',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 11,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            // Recipient Address Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Recipient Address',
                  style: TextStyle(color: kwhitecolor),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 8, right: 20),
              child: customContainer(
                70,
                size.width * 0.9,
                BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 2,
                      spreadRadius: 0.1,
                      offset: const Offset(0.8, 3),
                      color: widget.isDarkMode ? kBtcColor : kbackgrounWhite,
                    ),
                  ],
                  color: widget.isDarkMode ? kdarkblackcolor : kblackcolor,
                  borderRadius: BorderRadius.circular(20),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _recipientAddressController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Enter Bitcoin address',
                          hintStyle: TextStyle(color: Colors.white70),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, color: kBtcColor),
                      onPressed: startScanning,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Amount Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Amount (BTC)',
                  style: TextStyle(color: kwhitecolor),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 8, right: 20),
              child: customContainer(
                70,
                size.width * 0.9,
                BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 2,
                      spreadRadius: 0.1,
                      offset: const Offset(0.8, 3),
                      color: widget.isDarkMode ? kBtcColor : kbackgrounWhite,
                    ),
                  ],
                  color: widget.isDarkMode ? kdarkblackcolor : kblackcolor,
                  borderRadius: BorderRadius.circular(20),
                ),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: '0.001',
                    hintStyle: TextStyle(color: Colors.white70),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Send Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: isTransactionPending ? null : _sendTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kBtcColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: isTransactionPending
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Send Bitcoin',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget customContainer(
    double height,
    double width,
    BoxDecoration decoration,
    Widget child,
  ) {
    return Container(
      height: height,
      width: width,
      decoration: decoration,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: child,
    );
  }
}
