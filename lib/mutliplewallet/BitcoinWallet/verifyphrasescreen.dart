import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ratel_wallet/authenticate/setpasscodescreen.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/screens/introscreen.dart';
import 'package:ratel_wallet/theme/colors.dart';

class VerifyMnemonicPage extends StatefulWidget {
  final String mnemonic;
  final String walletAddress; // Passed from previous screen

  const VerifyMnemonicPage({
    super.key,
    required this.mnemonic,
    required this.walletAddress,
  });

  @override
  _VerifyMnemonicPageState createState() => _VerifyMnemonicPageState();
}

class _VerifyMnemonicPageState extends State<VerifyMnemonicPage> {
  late List<TextEditingController> controllers;
  late Set<int> emptyIndices;
  late List<String> originalMnemonicWords; // FIXED: Keep original for checks

  @override
  void initState() {
    super.initState();

    originalMnemonicWords = widget.mnemonic.split(" "); // FIXED: Original order (no shuffle)
    controllers = List.generate(originalMnemonicWords.length, (_) => TextEditingController());

    // FIXED: Randomize ONLY blank positions (4 random indices)
    emptyIndices = <int>{};
    final random = Random();
    while (emptyIndices.length < 4) {
      emptyIndices.add(random.nextInt(originalMnemonicWords.length));
    }

    // FIXED: Pre-fill non-blanks in ORIGINAL sequential order
    for (int i = 0; i < originalMnemonicWords.length; i++) {
      if (!emptyIndices.contains(i)) {
        controllers[i].text = originalMnemonicWords[i];
      }
    }
  }

  @override
  void dispose() {
    for (var c in controllers) c.dispose();
    super.dispose();
  }

  void navigateToIntro() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const Introscreen()),
      (Route<dynamic> route) => false,
    );
  }

  void _onVerifyTap() {
    bool isCorrect = true;
    for (int i in emptyIndices) {
      if (controllers[i].text.trim() != originalMnemonicWords[i]) { // FIXED: Check against ORIGINAL
        isCorrect = false;
        break;
      }
    }

    if (!isCorrect) {
      showCustomSnackBar(context, tr('errors_text'));
      // FIXED: Clear blanks for retry
      for (int i in emptyIndices) {
        controllers[i].clear();
      }
      // Optional: Add shake animation (e.g., via AnimationController)
      return;
    }

    showCustomSnackBar(context, tr('verify_1_text'));

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => SetBitcoinWalletPassCodeScreen(
          walletAddress: widget.walletAddress,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final tween = Tween(begin: const Offset(0.0, 1.0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeInOut));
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
          iconTheme: IconThemeData(color: kgreencolor),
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
                  style: TextStyle( // FIXED: Fallback—no GoogleFonts
                    fontWeight: FontWeight.w500,
                    fontSize: 17,
                    color: kwhitecolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  tr('verifytextheader_2'),
                  style: TextStyle( // FIXED: Fallback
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
                        itemCount: originalMnemonicWords.length, // FIXED: Use original length
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 8,
                          childAspectRatio: 3,
                          crossAxisCount: 2,
                        ),
                        itemBuilder: (context, index) {
                          final isEmpty = emptyIndices.contains(index);
                          return Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Container(
                              height: 45,
                              decoration: BoxDecoration(
                                color: kblackcolor,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: isEmpty
                                        ? kgreycolor.withOpacity(0.4)
                                        : kgreencolor.withOpacity(0.6),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 12),
                                  Text(
                                    "${index + 1}", // FIXED: Sequential numbers (1-12)
                                    style:  TextStyle(
                                      color: kwhitecolor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: controllers[index],
                                      readOnly: !isEmpty,
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.only(left: 10),
                                      ),
                                      style:  TextStyle(
                                        color: kwhitecolor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                      onSubmitted: (value) {
                                        // FIXED: Auto-advance to next blank
                                        if (isEmpty) {
                                          final nextBlank = emptyIndices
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
                      color: kgreencolor,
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