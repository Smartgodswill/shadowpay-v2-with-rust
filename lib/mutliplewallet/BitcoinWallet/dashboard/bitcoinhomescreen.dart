import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:ratel_wallet/customutils/utils.dart' as utils;
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/dashboard/receivebitcoinscreen.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/dashboard/sendbitcoinscreen.dart';
import 'package:ratel_wallet/network_services/pricepoint.dart';
import 'package:ratel_wallet/rust_bridgecreationwallet.dart';
import 'package:ratel_wallet/theme/colors.dart';
// for customContainer, etc.

class BitcoinWalletHomeScreen extends StatefulWidget {
  final Usersdatamodels wallet;

  const BitcoinWalletHomeScreen({super.key, required this.wallet});

  @override
  State<BitcoinWalletHomeScreen> createState() =>
      _BitcoinWalletHomeScreenState();
}

class _BitcoinWalletHomeScreenState extends State<BitcoinWalletHomeScreen> {
  bool isDarkMode = true;
  List<PricePoint> _prices = [];
  bool isEnabled = false;
  String currentAddress = '';
  Timer? _priceUpdateTimer;
  Timer? _scanningTimer;
  final _secureStorage = const FlutterSecureStorage();
  final spWallet = SpWallet();
  bool isSilentPaymentEnabled = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _startSilentPaymentScan() async {
    print('🛰️ Starting Silent Payment Scan...');

    try {
      // Show which wallet we're scanning for clarity
      print('🔍 Scanning wallet: ${widget.wallet.sp_address}');
      print('🧠 PRIVATE SCAN: ${widget.wallet.scanPrivHex}');
      print('💰 PUBLIC SCAN : ${widget.wallet.spendPubHex}');

      final outputsJson = await fetchOutputsFromBlockchain();
      print('📦 Blockchain outputs fetched: $outputsJson');

      final result = spWallet.sp_scan_for_received_outputs(
        scanPrivHex: widget.wallet.scanPrivHex!,
        spendPubHex: widget.wallet.spendPubHex!,
        outputsJson: outputsJson,
      );

      print('✅ Initial scan result: $result');

      // Schedule repeated scans every 5 minutes
      _scanningTimer?.cancel();
      _scanningTimer = Timer.periodic(const Duration(minutes: 5), (_) async {
        print('🔁 Performing scheduled re-scan...');
        try {
          final repeatOutputs = await fetchOutputsFromBlockchain();
          final repeatResult = spWallet.sp_scan_for_received_outputs(
            scanPrivHex: widget.wallet.scanPrivHex ?? "",
            spendPubHex: widget.wallet.spendPubHex ?? "",
            outputsJson: repeatOutputs,
          );
          print('✅ Re-scan result: $repeatResult');
        } catch (err) {
          print('⚠️ Error during re-scan: $err');
        }
      });
    } catch (e) {
      print('❌ Error scanning SP outputs: $e');
    }
  }

  String _baseUrlFor(String spAddress) {
    return spAddress.startsWith('tsp1')
        ? 'https://blockstream.info/testnet'
        : 'https://blockstream.info';
  }

  Future<String> fetchOutputsFromBlockchain() async {
    final spAddress = widget.wallet.sp_address;
    final baseUrl = _baseUrlFor(spAddress);
    final blocksUrl = '$baseUrl/api/blocks/tip/hash';
    final txUrlBase = '$baseUrl/api/tx';

    try {
      final tipResponse = await http.get(Uri.parse(blocksUrl));
      if (tipResponse.statusCode != 200) return '[]';
      final tipHash = tipResponse.body.trim();
      final blockResponse = await http.get(
        Uri.parse('$baseUrl/api/block/$tipHash/txs'),
      );
      if (blockResponse.statusCode != 200) return '[]';
      final List txs = jsonDecode(blockResponse.body);
      final List<Map<String, String>> spOutputs = [];
      for (final tx in txs) {
        final txid = tx['txid'] as String;
        for (int vout = 0; vout < tx['vout'].length; vout++) {
          final output = tx['vout'][vout];
          final scriptPubKeyHex = output['scriptpubkey'] as String;
          if (!scriptPubKeyHex.startsWith('5120')) continue;
          final outputPubkey = scriptPubKeyHex.substring(4);
          String? ephemeralPub;
          for (final input in tx['vin']) {
            final witness = input['witness'] as List?;
            if (witness == null || witness.isEmpty) continue;
            final first = witness.first as String;
            if (first.length == 66 &&
                (first.startsWith('02') || first.startsWith('03'))) {
              ephemeralPub = first;
              break;
            }
          }
          if (ephemeralPub != null) {
            spOutputs.add({
              "ephemeral_pub": ephemeralPub,
              "output_pubkey": outputPubkey,
            });
          }
        }
      }

      final result = jsonEncode(spOutputs);
      print('SP Outputs (latest block): $result');
      return result;
    } catch (e) {
      print('Global scan error: $e');
      return '[]';
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final sats = int.tryParse(widget.wallet.bitcoin_bal) ?? 0;
    final btc = sats / 100000000;
    final formattedBtc = btc.toStringAsFixed(8);

    return Scaffold(
      backgroundColor: isDarkMode ? kgreencolor : kdarkblackcolor,
      drawer: const Drawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: utils.customContainer(
                45,
                size.width,
                BoxDecoration(
                  color: isDarkMode ? kgreencolor : kdarkblackcolor,
                ),
                Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.menu, color: kwhitecolor),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: size.width / 1.7),
                      child: Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: CircleAvatar(
                              radius: 25,
                              backgroundColor: isDarkMode
                                  ? kdarkblackcolor
                                  : kgreencolor,
                              child: IconButton(
                                onPressed: () {},
                                icon: Icon(
                                  Icons.notification_important,
                                  color: kwhitecolor,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: CircleAvatar(
                              backgroundColor: isDarkMode
                                  ? kdarkblackcolor
                                  : kgreencolor,
                              radius: 25,
                              child: IconButton(
                                onPressed: () {
                                  setState(() {
                                    isDarkMode = !isDarkMode;
                                  });
                                },
                                icon: Icon(
                                  isDarkMode
                                      ? Icons.dark_mode
                                      : Icons.light_mode,
                                  color: kwhitecolor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: size.height,
              color: kblackcolor,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  utils.customContainer(
                    size.height * 0.2,
                    size.width,
                    BoxDecoration(
                      color: isDarkMode ? kgreencolor : kdarkblackcolor,
                    ),
                    Container(),
                  ),
                  Positioned(
                    top: 10,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: utils.customContainer(
                        size.height / 3,
                        size.width * 0.9,
                        BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              spreadRadius: 0.9,
                              offset: const Offset(0.4, 6),
                              color: kgreycolor,
                              blurStyle: BlurStyle.solid,
                            ),
                          ],
                          color: isDarkMode
                              ? kdarkblackcolor
                              : const Color.fromARGB(255, 214, 214, 214),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        Column(
                          children: [
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Bitcoin Wallet',
                                  style: TextStyle(
                                    color: isDarkMode
                                        ? kwhitecolor
                                        : kdarkblackcolor,
                                    fontSize: 15,
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_drop_down,
                                  color: isDarkMode
                                      ? kwhitecolor
                                      : kdarkblackcolor,
                                ),
                              ],
                            ),

                            const SizedBox(height: 15),

                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Text(
                                    'Available balance',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      color: isDarkMode
                                          ? kwhitecolor
                                          : kblackcolor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Text(
                                    '₿${formattedBtc}',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 27,
                                      color: isDarkMode
                                          ? kwhitecolor
                                          : kblackcolor,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    print(widget.wallet);
                                  },
                                  icon: Icon(
                                    Icons.visibility,
                                    color: isDarkMode
                                        ? kwhitecolor
                                        : kblackcolor,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Text(
                                    "\$2500 as at today",
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                      color: isDarkMode
                                          ? kgreencolor
                                          : kgreencolor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _buildActionButton(
                                  icon: Icons.shopping_bag_outlined,
                                  label: 'Buy',
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      PageRouteBuilder(
                                        transitionDuration: const Duration(
                                          milliseconds: 450,
                                        ),
                                        pageBuilder:
                                            (
                                              context,
                                              animation,
                                              secondaryAnimation,
                                            ) => SendBitcoinScreen(
                                              ammount: formattedBtc,
                                              wallet: widget.wallet,
                                              isSilentPayment:
                                                  isSilentPaymentEnabled,
                                              isDarkMode: isDarkMode,
                                            ),
                                        transitionsBuilder:
                                            (
                                              context,
                                              animation,
                                              secondaryAnimation,
                                              child,
                                            ) {
                                              const begin = Offset(
                                                1.0,
                                                0.0,
                                              ); // Slide from right
                                              const end = Offset.zero;
                                              const curve = Curves.easeInOut;

                                              var tween = Tween(
                                                begin: begin,
                                                end: end,
                                              ).chain(CurveTween(curve: curve));

                                              return SlideTransition(
                                                position: animation.drive(
                                                  tween,
                                                ),
                                                child: child,
                                              );
                                            },
                                      ),
                                    );
                                  },
                                  child: _buildActionButton(
                                    icon: Icons.arrow_outward_outlined,
                                    label: 'Send',
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      PageRouteBuilder(
                                        transitionDuration: const Duration(
                                          milliseconds: 450,
                                        ),
                                        pageBuilder:
                                            (
                                              context,
                                              animation,
                                              secondaryAnimation,
                                            ) => ReceiveBitcoinScreen(
                                              wallet: widget.wallet,
                                              isSilentEnabled:
                                                  isSilentPaymentEnabled,
                                              isDarkMode: isDarkMode,
                                            ),
                                        transitionsBuilder:
                                            (
                                              context,
                                              animation,
                                              secondaryAnimation,
                                              child,
                                            ) {
                                              const begin = Offset(
                                                1.0,
                                                0.0,
                                              ); // Slide from right
                                              const end = Offset.zero;
                                              const curve = Curves.easeInOut;

                                              var tween = Tween(
                                                begin: begin,
                                                end: end,
                                              ).chain(CurveTween(curve: curve));

                                              return SlideTransition(
                                                position: animation.drive(
                                                  tween,
                                                ),
                                                child: child,
                                              );
                                            },
                                      ),
                                    );
                                  },

                                  child: _buildActionButton(
                                    icon: Icons.arrow_downward_rounded,
                                    label: 'Receive',
                                  ),
                                ),
                                _buildActionButton(
                                  icon: Icons.more_vert,
                                  label: 'More',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: size.height / 2.8,
                    child: utils.customContainer(
                      size.height * 0.6,
                      size.width,
                      const BoxDecoration(color: Colors.transparent),
                      SingleChildScrollView(
                        child: Column(
                          children: [
                            const SizedBox(height: 45),
                            utils.customContainer(
                              90,
                              size.width * 0.9,
                              BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: isDarkMode
                                    ? kblackcolor
                                    : kdarkblackcolor,
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 0.9,
                                    spreadRadius: 0.9,
                                    offset: const Offset(0.3, 0.9),
                                    color: isDarkMode
                                        ? kgreencolor
                                        : kwhitecolor,
                                    blurStyle: BlurStyle.solid,
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(left: 10, top: 10),
                                    child: Text(
                                      'BackUp your Wallet.\nsave your wallet now!!',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 80,
                                      top: 8,
                                    ),
                                    child: utils.customContainer(
                                      35,
                                      100,
                                      BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        color: kgreencolor,
                                      ),
                                      const Center(
                                        child: Text(
                                          'BackUp',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            utils.customContainer(
                              180,
                              size.width * 0.9,
                              BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: isDarkMode
                                    ? kblackcolor
                                    : kdarkblackcolor,
                                boxShadow: [
                                  BoxShadow(
                                    blurRadius: 0.9,
                                    spreadRadius: 0.9,
                                    offset: const Offset(0.3, 0.9),
                                    color: isDarkMode
                                        ? kgreencolor
                                        : kwhitecolor,
                                    blurStyle: BlurStyle.solid,
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: 10,
                                          top: 20,
                                        ),
                                        child: Text(
                                          'Silent Payments',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 25,
                                          ),
                                        ),
                                      ),
                                      Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(
                                              left: 90,
                                              top: 20,
                                            ),
                                            child: CircleAvatar(
                                              radius: 24,
                                              backgroundColor: kgreycolor,
                                              child: Center(
                                                child: Icon(
                                                  Icons.currency_bitcoin,
                                                  color: kwhitecolor,
                                                  size: 30,
                                                ),
                                              ),
                                            ),
                                          ),

                                          Positioned(
                                            left: 119.5,
                                            top: 45,
                                            child: Icon(
                                              Icons.lock,
                                              color: kwhitecolor,
                                              size: 30,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                          left: 10,
                                          top: 0,
                                        ),
                                        child: Text(
                                          'Start scanning for transactions \nsent to your Silent Payment address',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                          top: 15,
                                        ),
                                        child: Switch(
                                          activeColor: isDarkMode
                                              ? kgreencolor
                                              : kwhitecolor,
                                          value: isSilentPaymentEnabled,
                                          onChanged: (value) async {
                                            setState(() {
                                              isSilentPaymentEnabled = value;
                                            });
                                            if (value) {
                                              await _startSilentPaymentScan();
                                            } else {
                                              // Stop scanning if you have a periodic timer
                                              _scanningTimer?.cancel();
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 10,
                                        ),
                                        child: Text(
                                          'What are Silent Payment?',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(0.0),
                                        child: Icon(
                                          Icons.error_outline,
                                          color: kgreycolor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({required IconData icon, required String label}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: isDarkMode ? kblackcolor : kgreencolor,
            child: Icon(icon, color: isDarkMode ? kwhitecolor : kblackcolor),
          ),
          Text(
            label,
            style: TextStyle(color: isDarkMode ? kwhitecolor : kblackcolor),
          ),
        ],
      ),
    );
  }
}
