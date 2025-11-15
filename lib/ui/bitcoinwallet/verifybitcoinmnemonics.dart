// ignore_for_file: deprecated_member_use

import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/error_codes.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/bitcoinwallet/passcodescreen.dart';

class VerifyBitcoinMnemonics extends StatefulWidget {
  final String mnemonic;
  final String walletAddress;
  const VerifyBitcoinMnemonics({
    super.key,
    required this.mnemonic,
    required this.walletAddress,
  });

  @override
  State<VerifyBitcoinMnemonics> createState() => _VerifyBitcoinMnemonicsState();
}

class _VerifyBitcoinMnemonicsState extends State<VerifyBitcoinMnemonics> {
  late List<TextEditingController> _controller;
  late Set<int> _emptyIndexes;
  late List<String> originalMnemonicWords;

  @override
  void initState() {
    super.initState();
    originalMnemonicWords = widget.mnemonic.split(" ");
    _controller = List.generate(
      originalMnemonicWords.length,
      (_) => TextEditingController(),
    );
    _emptyIndexes = <int>{};
    final random = Random();
    while (_emptyIndexes.length < 4) {
      _emptyIndexes.add(random.nextInt(originalMnemonicWords.length));
    }
    for (int i = 0; i < originalMnemonicWords.length; i++) {
      if (!_emptyIndexes.contains(i)) {
        _controller[i].text = originalMnemonicWords[i];
      }
    }
  }

  @override
  void dispose() {
    for (var c in _controller) c.dispose();
    super.dispose();
  }

  void navigateToIntro() {
    Navigator.pop(context);
  }

  void _onVerifyTap() {
    bool isCorrect = true;
    for (int i in _emptyIndexes) {
      if (_controller[i].text.trim() != originalMnemonicWords[i]) {
        isCorrect = false;
        break;
      }
    }
    if (!isCorrect) {
      showCustomSnackBar(context, tr('errors_text'));
      for (int i in _emptyIndexes) {
        _controller[i].clear();
      }
      return;
    }
    showCustomSnackBar(context, tr('verify_1_text'));
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => SetBitcoinWalletPassCodeScreen(walletAddress: widget.walletAddress),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final tween = Tween(
            begin: const Offset(0.0, 1.0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
      ),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) navigateToIntro();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kblackcolor,
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: kBtcColor),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: navigateToIntro,
          ),
        ),
        backgroundColor: kblackcolor,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Text(
                  tr('verifytextheader_1'),
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 17,
                    color: kwhitecolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  tr('verifytextheader_2'),
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: kgreycolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                customContainer(
                  size.height * 0.5,
                  size.width * 0.9,
                  BoxDecoration(color: kblackcolor),
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 25),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: originalMnemonicWords.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisSpacing: 2,
                              mainAxisSpacing: 8,
                              childAspectRatio: 3,
                              crossAxisCount: 2,
                            ),
                        itemBuilder: (context, index) {
                          final isEmpty = _emptyIndexes.contains(index);
                          return Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: kblackcolor,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: isEmpty
                                        ? kgreycolor.withOpacity(0.4)
                                        : kBtcColor.withOpacity(0.6),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 12),
                                  Text(
                                    "${index + 1}",
                                    style: TextStyle(
                                      color: kwhitecolor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _controller[index],
                                      readOnly: !isEmpty,
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.only(
                                          left: 10,
                                        ),
                                      ),
                                      style: TextStyle(
                                        color: kwhitecolor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      onSubmitted: (value) {
                                        if (isEmpty) {
                                          final nextBlank = _emptyIndexes
                                              .where((idx) => idx > index)
                                              .firstOrNull;
                                          if (nextBlank != null) {
                                            FocusScope.of(context).nextFocus();
                                          }
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 89),
                InkWell(
                  onTap: _onVerifyTap,
                  child: customContainer(
                    45,
                    size.width * 0.8,
                    BoxDecoration(
                      color: kBtcColor,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    Center(
                      child: Text(
                        tr('verifytext'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
