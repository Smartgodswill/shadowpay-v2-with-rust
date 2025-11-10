import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

class ReceiveBitcoinScreen extends StatefulWidget {
  final Usersdatamodels wallet;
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final address = widget.isSilentEnabled
        ? widget.wallet.sp_address
        : widget.wallet.bitcoin_address;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Receive Bitcoin',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: kgreencolor),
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
            const SizedBox(height: 40),

            /// QR Code
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                customContainer(
                  300,
                  size.width * 0.8,
                  BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: widget.isDarkMode ? kgreencolor : kwhitecolor,
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 3,
                        spreadRadius: 1,
                        offset: const Offset(3, 3),
                        color: widget.isDarkMode
                            ? const Color.fromARGB(255, 96, 95, 95)
                            : kgreencolor,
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
              padding: const EdgeInsets.only(left: 25, right: 25),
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
                      color: widget.isDarkMode ? kgreencolor : kbackgrounWhite,
                    ),
                  ],
                  color: widget.isDarkMode ? kdarkblackcolor : kblackcolor,
                  borderRadius: BorderRadius.circular(20),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 13),
                    child: TextFormField(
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
                        hintText: address,
                        hintStyle: const TextStyle(color: Colors.white70),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.only(left: 25, right: 25),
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
                      color: widget.isDarkMode ? kgreencolor : kbackgrounWhite,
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
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: const TextStyle(color: Colors.white70),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 50),

            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        ShareInvoiceScreen(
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
                  color: kgreencolor,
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
            ),

            const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}

class ShareInvoiceScreen extends StatefulWidget {
  final Usersdatamodels wallet;
  final bool isSilentEnabled;
  final bool isDarkMode;
  final String amount;

  const ShareInvoiceScreen({
    super.key,
    required this.wallet,
    required this.isSilentEnabled,
    required this.isDarkMode,
    required this.amount,
  });

  @override
  State<ShareInvoiceScreen> createState() => _ShareInvoiceScreenState();
}

class _ShareInvoiceScreenState extends State<ShareInvoiceScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  Future<void> _shareInvoice() async {
    try {
      final Uint8List? imageBytes = await _screenshotController.capture();

      if (imageBytes != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = await File('${directory.path}/invoice.png').create();
        await imagePath.writeAsBytes(imageBytes);

        await Share.shareXFiles(
          [XFile(imagePath.path)],
          text:
              "Here's my ShadowPay Bitcoin payment request:\nAddress: ${widget.isSilentEnabled ? widget.wallet.sp_address : widget.wallet.bitcoin_address}\nAmount: ${widget.amount.isEmpty ? 'N/A' : widget.amount} BTC",
        );
      }
    } catch (e) {
      print(e);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to share invoice: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final address = widget.isSilentEnabled
        ? widget.wallet.sp_address
        : widget.wallet.bitcoin_address;

    final bool hasAmount =
        widget.amount.isNotEmpty && double.tryParse(widget.amount) != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Share Invoice",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: kgreencolor),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: widget.isDarkMode ? kblackcolor : kdarkblackcolor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),

            /// Invoice Container
            Screenshot(
              controller: _screenshotController,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? Colors.grey[900] : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 3,
                      spreadRadius: 1,
                      offset: const Offset(3, 3),
                      color: widget.isDarkMode
                          ? Colors.grey.shade800
                          : kgreencolor,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// ShadowPay Logo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.currency_bitcoin,
                          size: 32,
                          color: widget.isDarkMode
                              ? kgreencolor
                              : kdarkblackcolor,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "SHADOWPAY INVOICE",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: widget.isDarkMode
                                ? kgreencolor
                                : kdarkblackcolor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: widget.isDarkMode
                            ? kgreencolor.withOpacity(0.1)
                            : kgreencolor,
                      ),
                      child: QrImageView(
                        data: address,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (hasAmount)
                      Column(
                        children: [
                          Text(
                            "Requested Amount",
                            style: TextStyle(
                              fontSize: 14,
                              color: widget.isDarkMode
                                  ? Colors.white70
                                  : Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "${widget.amount} BTC",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: widget.isDarkMode
                                  ? kgreencolor
                                  : kdarkblackcolor,
                            ),
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),

                    /// Address section
                    Text(
                      "Wallet Address",
                      style: TextStyle(
                        fontSize: 14,
                        color: widget.isDarkMode
                            ? Colors.white70
                            : Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      address,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: widget.isDarkMode
                            ? Colors.white
                            : Colors.black87,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 20),
                    Divider(
                      color: widget.isDarkMode
                          ? Colors.white30
                          : Colors.grey[400],
                      thickness: 0.6,
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "Generated securely via ShadowPay Wallet",
                      style: TextStyle(
                        color: widget.isDarkMode
                            ? Colors.white38
                            : Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            /// Share Button
            GestureDetector(
              onTap: _shareInvoice,
              child: customContainer(
                50,
                MediaQuery.of(context).size.width * 0.8,
                BoxDecoration(
                  color: kgreencolor,
                  borderRadius: BorderRadius.circular(25),
                ),
                Center(
                  child: Text(
                    'Share Invoice',
                    style: TextStyle(
                      color: kwhitecolor,
                      fontWeight: FontWeight.bold,
                    ),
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
}
