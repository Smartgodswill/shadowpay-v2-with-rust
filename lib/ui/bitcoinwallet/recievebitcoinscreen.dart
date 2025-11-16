import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_ble_peripheral/flutter_ble_peripheral.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:crypto/crypto.dart';

class ReceiveBitcoinScreen extends StatefulWidget {
  final WalletData wallet;
  final bool isSilentEnabled;
  final bool isDarkMode;

  const ReceiveBitcoinScreen({
    super.key,
    required this.wallet,
    required this.isSilentEnabled,
    required this.isDarkMode,
  });

  @override
  State<ReceiveBitcoinScreen> createState() => _ReceiveBitcoinScreenState();
}

class _ReceiveBitcoinScreenState extends State<ReceiveBitcoinScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  bool isAdvertising = false;
  bool isScanning = false;
  List<ScanResult> discoveredDevices = [];
  BluetoothDevice? connectedDevice;
  String? receivedAddress;
  String? pairingCode; // 6-digit pairing code for seller (broadcaster)
  String? receivedPairingCode; // Pairing code received from buyer (scanner)

  final FlutterBlePeripheral blePeripheral = FlutterBlePeripheral();
  
  // BLE Service and Characteristic UUIDs for Bitcoin address transfer
  static const String serviceUuid = "6E400001-B5A3-F393-E0A9-E50E24DCCA9E";
  static const String addressCharacteristicUuid = "6E400002-B5A3-F393-E0A9-E50E24DCCA9E";
  static const String pairingCodeCharacteristicUuid = "6E400003-B5A3-F393-E0A9-E50E24DCCA9E";
  
  StreamSubscription<List<ScanResult>>? _scanSubscription;

  @override
  void initState() {
    super.initState();
    final address = widget.isSilentEnabled
        ? widget.wallet.sp_address
        : widget.wallet.address;
    _addressController.text = address ?? 'No address available';
  }

  @override
  void dispose() {
    if (isAdvertising) stopBluetoothBroadcast();
    if (isScanning) stopScanning();
    _scanSubscription?.cancel();
    _amountController.dispose();
    _addressController.dispose();
    super.dispose();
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

  // Generate a random 6-digit pairing code
  String _generatePairingCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString(); // 6-digit code (100000-999999)
  }



Future<void> startBluetoothBroadcast(String address) async {
  try {
    // Generate 6-digit pairing code
    final code = _generatePairingCode();
    setState(() => pairingCode = code);
    
    // Include address and pairing code in advertisement data
    // Format: "BTC:address|pairingCode"
    final addressBytes = utf8.encode(address);
    final digest = md5.convert(addressBytes);
    final shortAddress = '${address.substring(0, 8)}-${digest.toString().substring(0, 8)}';
    
    // Combine address and pairing code: "BTC:shortAddress|code"
    final advertisementPayload = 'BTC:$shortAddress|$code';
    final manufacturerData = Uint8List.fromList(utf8.encode(advertisementPayload));

    final advertiseData = AdvertiseData(
      includeDeviceName: true,
      manufacturerId: 0xFFFF,
      manufacturerData: manufacturerData,
    );

    await blePeripheral.start(advertiseData: advertiseData);
    setState(() => isAdvertising = true);

    _showSnackbar("Broadcasting with pairing code: $code");
    print("🔥 Broadcasting address with pairing code: $code");
  } catch (e) {
    _showSnackbar("Bluetooth broadcast failed: $e", isError: true);
    print("❌ Bluetooth broadcast error: $e");
  }
}


  Future<void> stopBluetoothBroadcast() async {
    try {
      await blePeripheral.stop();
      setState(() {
        isAdvertising = false;
        pairingCode = null; // Clear pairing code when stopping
      });
      _showSnackbar("Stopped Bluetooth broadcast");
      print("🛑 Bluetooth broadcast stopped");
    } catch (e) {
      _showSnackbar("Failed to stop Bluetooth: $e", isError: true);
      print("❌ Bluetooth stop error: $e");
    }
  }

  Future<void> startScanning() async {
    try {
      // Stop advertising if active
      if (isAdvertising) {
        await stopBluetoothBroadcast();
      }

      // Check if Bluetooth is available
      if (await FlutterBluePlus.isSupported == false) {
        _showSnackbar("Bluetooth not supported on this device", isError: true);
        return;
      }

      // Request permissions
      await FlutterBluePlus.turnOn();

      setState(() {
        isScanning = true;
        discoveredDevices.clear();
        receivedAddress = null;
      });

      // Start scanning
      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        if (mounted) {
          setState(() {
            // Filter devices that are broadcasting Bitcoin addresses
            discoveredDevices = results.where((result) {
              final advData = result.advertisementData;
              final deviceName = advData.advName;
              // Check if device name starts with "BTC:" or has manufacturer data
              return (deviceName.isNotEmpty && deviceName.startsWith("BTC:")) ||
                  advData.manufacturerData.isNotEmpty ||
                  advData.serviceUuids.any((uuid) => uuid.toString().toUpperCase() == serviceUuid.toUpperCase());
            }).toList();
          });
        }
      }, onError: (error) {
        print("❌ Scan error: $error");
        _showSnackbar("Scan error: $error", isError: true);
      });

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 10),
        withServices: [Guid(serviceUuid)],
      );

      _showSnackbar("Scanning for nearby devices...");
      print("🔍 Started scanning for Bitcoin addresses");

      // Auto-stop after 10 seconds
      Future.delayed(const Duration(seconds: 10), () {
        if (isScanning) {
          stopScanning();
        }
      });
    } catch (e) {
      _showSnackbar("Failed to start scanning: $e", isError: true);
      print("❌ Scan start error: $e");
      setState(() => isScanning = false);
    }
  }

  Future<void> stopScanning() async {
    try {
      await FlutterBluePlus.stopScan();
      _scanSubscription?.cancel();
      setState(() => isScanning = false);
      _showSnackbar("Stopped scanning");
      print("🛑 Scanning stopped");
    } catch (e) {
      _showSnackbar("Failed to stop scanning: $e", isError: true);
      print("❌ Stop scan error: $e");
    }
  }

  // Show pairing code verification dialog
  Future<bool> _showPairingCodeVerificationDialog(String receivedCode) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: widget.isDarkMode ? kdarkblackcolor : kblackcolor,
          title: Text(
            'Verify Pairing Code',
            style: TextStyle(color: kwhitecolor, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'The other device shows this pairing code:',
                style: TextStyle(color: kwhitecolor, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
                decoration: BoxDecoration(
                  color: kBtcColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: kBtcColor, width: 2),
                ),
                child: Text(
                  receivedCode,
                  style: TextStyle(
                    color: kBtcColor,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Does this code match what you see on the other device?',
                style: TextStyle(color: kwhitecolor, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'No, Reject',
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: Text('Yes, Match'),
            ),
          ],
        );
      },
    ) ?? false;
  }

  Future<void> connectToDevice(ScanResult result) async {
    try {
      _showSnackbar("Connecting to device...");
      final device = result.device;

      // Connect to device
      await device.connect(timeout: const Duration(seconds: 5));
      setState(() => connectedDevice = device);

      print("✅ Connected to ${device.remoteId}");

      // Extract pairing code and address from advertisement data
      final advData = result.advertisementData;
      String? extractedAddress;
      String? extractedPairingCode;

      // Try to extract from manufacturer data (primary method)
      if (advData.manufacturerData.isNotEmpty) {
        final data = advData.manufacturerData.values.first;
        final addressData = utf8.decode(data);
        
        // Parse format: "BTC:address|pairingCode"
        if (addressData.startsWith("BTC:")) {
          final parts = addressData.substring(4).split('|');
          if (parts.length >= 2) {
            extractedAddress = parts[0];
            extractedPairingCode = parts[1];
          } else if (parts.length >= 1) {
            extractedAddress = parts[0];
          }
        }
      }

      // If not found in manufacturer data, try device name
      if (extractedAddress == null && advData.advName.isNotEmpty && advData.advName.startsWith("BTC:")) {
        final parts = advData.advName.substring(4).split('|');
        if (parts.length >= 2) {
          extractedAddress = parts[0];
          extractedPairingCode = parts[1];
        } else if (parts.length >= 1) {
          extractedAddress = parts[0];
        }
      }

      // Discover services and try to read from characteristics
      List<BluetoothService> services = await device.discoverServices();
      BluetoothService? addressService;
      
      for (var service in services) {
        if (service.uuid.toString().toUpperCase() == serviceUuid.toUpperCase()) {
          addressService = service;
          break;
        }
      }

      if (addressService != null) {
        // Try to read pairing code from characteristic
        for (var characteristic in addressService.characteristics) {
          if (characteristic.uuid.toString().toUpperCase() ==
              pairingCodeCharacteristicUuid.toUpperCase()) {
            try {
              final value = await characteristic.read();
              extractedPairingCode = utf8.decode(value);
            } catch (e) {
              print("Could not read pairing code from characteristic: $e");
            }
            break;
          }
        }

        // Try to read address from characteristic
        for (var characteristic in addressService.characteristics) {
          if (characteristic.uuid.toString().toUpperCase() ==
              addressCharacteristicUuid.toUpperCase()) {
            try {
              final value = await characteristic.read();
              extractedAddress = utf8.decode(value);
            } catch (e) {
              print("Could not read address from characteristic: $e");
            }
            break;
          }
        }
      }

      // Verify pairing code if we received one
      if (extractedPairingCode != null && extractedPairingCode.length == 6) {
        setState(() => receivedPairingCode = extractedPairingCode);
        
        // Show verification dialog
        final verified = await _showPairingCodeVerificationDialog(extractedPairingCode);
        
        if (!verified) {
          _showSnackbar("Pairing code mismatch. Connection rejected.", isError: true);
          await device.disconnect();
          setState(() => connectedDevice = null);
          return;
        }
        
        _showSnackbar("Pairing code verified! ✓");
      } else {
        // No pairing code found - warn user but allow connection
        _showSnackbar("Warning: No pairing code found. Proceed with caution.", isError: true);
      }

      // If we have an address, set it
      if (extractedAddress != null && extractedAddress.isNotEmpty) {
        if (mounted) {
          setState(() {
            receivedAddress = extractedAddress;
          });
          _addressController.text = extractedAddress;
          _showSnackbar("Address received via Bluetooth!");
          print("📥 Received address: ${extractedAddress.substring(0, 10)}...");
        }
      } else {
        _showSnackbar("Could not extract address from device", isError: true);
      }

      // Disconnect after reading
      await device.disconnect();
      setState(() => connectedDevice = null);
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
    final address =
        widget.isSilentEnabled ? widget.wallet.sp_address : widget.wallet.address;

    if (address == null || address.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Receive Bitcoin', style: TextStyle(color: Colors.white)),
          iconTheme: const IconThemeData(color: kBtcColor),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
          ),
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: widget.isDarkMode ? kblackcolor : kdarkblackcolor,
        body:  Center(
          child: Text('No wallet address available', style: TextStyle(color: kwhitecolor)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receive Bitcoin', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: kBtcColor),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                customContainer(
                  300,
                  size.width * 0.8,
                  BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: widget.isDarkMode ? kBtcColor : kwhitecolor,
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 3,
                        spreadRadius: 1,
                        offset: const Offset(3, 3),
                        color: widget.isDarkMode
                            ? const Color.fromARGB(255, 96, 95, 95)
                            : kBtcColor,
                      ),
                    ],
                  ),
                  Center(
                    child: QrImageView(
                      data: address,
                      version: QrVersions.auto,
                      size: 260.0,
                      backgroundColor: widget.isDarkMode
                          ? const Color.fromARGB(0, 102, 102, 102)
                          : Colors.transparent,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Your bitcoin wallet address',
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
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 13),
                    child: TextFormField(
                      controller: _addressController,
                      readOnly: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.copy, color: Colors.white),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: address));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Address copied to clipboard"),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Request a specific amount',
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
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 13, top: 5),
                    child: TextFormField(
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'^\d*\.?\d{0,8}'),
                        ),
                      ],
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: const TextStyle(color: Colors.white70),
                        suffixIcon: _amountController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.white70),
                                onPressed: () => _amountController.clear(),
                              )
                            : null,
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Broadcast Section
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Broadcast your address',
                    style: TextStyle(color: kwhitecolor),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      icon: Icon(
                        Icons.bluetooth_searching,
                        color: isAdvertising ? Colors.green : kwhitecolor,
                        size: 30,
                      ),
                      onPressed: () async {
                        if (!isAdvertising) {
                          await startBluetoothBroadcast(address);
                        } else {
                          await stopBluetoothBroadcast();
                        }
                      },
                    ),
                  )
                ],
              ),
            ),
            // Pairing Code Display (when broadcasting)
            if (isAdvertising && pairingCode != null) ...[
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kBtcColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: kBtcColor, width: 2),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Pairing Code',
                        style: TextStyle(
                          color: kwhitecolor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        pairingCode!,
                        style: TextStyle(
                          color: kBtcColor,
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 8,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Share this code with the buyer.\nThey must see the SAME code on their screen.',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            // Scan Section
            Padding(
              padding: const EdgeInsets.only(left: 20, top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Scan for addresses',
                    style: TextStyle(color: kwhitecolor),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      icon: Icon(
                        isScanning ? Icons.bluetooth_disabled : Icons.bluetooth,
                        color: isScanning ? Colors.orange : kwhitecolor,
                        size: 30,
                      ),
                      onPressed: () async {
                        if (!isScanning) {
                          await startScanning();
                        } else {
                          await stopScanning();
                        }
                      },
                    ),
                  )
                ],
              ),
            ),
            // Discovered Devices List
            if (isScanning && discoveredDevices.isNotEmpty) ...[
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Found ${discoveredDevices.length} device(s)',
                    style: TextStyle(
                      color: kwhitecolor,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ...discoveredDevices.map((result) {
                final deviceName = result.advertisementData.advName.isEmpty
                    ? result.device.remoteId.toString()
                    : result.advertisementData.advName;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  child: customContainer(
                    60,
                    size.width * 0.9,
                    BoxDecoration(
                      color: widget.isDarkMode ? kdarkblackcolor : kblackcolor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: kBtcColor.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    InkWell(
                      onTap: () => connectToDevice(result),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    deviceName,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'RSSI: ${result.rssi} dBm',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: kBtcColor,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ],
            if (receivedAddress != null) ...[
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: customContainer(
                  50,
                  size.width * 0.9,
                  BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: Colors.green,
                      width: 2,
                    ),
                  ),
                  Center(
                    child: Text(
                      '✓ Address received via Bluetooth',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 35),
          /*  GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                       (
                      wallet: widget.wallet,
                      isSilentEnabled: widget.isSilentEnabled,
                      isDarkMode: widget.isDarkMode,
                      amount: _amountController.text,
                    ),
                    transitionsBuilder:
                        (context, animation, secondaryAnimation, child) {
                      final tween = Tween(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeInOut));
                      return SlideTransition(
                        position: animation.drive(tween),
                        child: child,
                      );
                    },
                  ),
                );
              },
              child: customContainer(
                50,
                size.width * 0.8,
                BoxDecoration(
                  color: kBtcColor,
                  borderRadius: BorderRadius.circular(25),
                ),
                Center(
                  child: Text(
                    'Done',
                    style: TextStyle(
                      color: kwhitecolor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),*/
            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}
