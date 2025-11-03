// ignore_for_file: library_private_types_in_public_api

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/setpasscodescreen.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/screens/introscreen.dart'; // ✅ Make sure this import path is correct

class VerifyMnemonicPage extends StatefulWidget {
  final String mnemonic;
  const VerifyMnemonicPage({super.key, required this.mnemonic});

  @override
  _VerifyMnemonicPageState createState() => _VerifyMnemonicPageState();
}

class _VerifyMnemonicPageState extends State<VerifyMnemonicPage> {
  late List<TextEditingController> controllers;
  late Set<int> emptyIndices;
  late List<String> mnemonicWords;

  @override
  void initState() {
    super.initState();

    mnemonicWords = widget.mnemonic.split(" ");
    controllers = List.generate(
      mnemonicWords.length,
      (_) => TextEditingController(),
    );

    final random = Random();
    emptyIndices = <int>{};
    while (emptyIndices.length < 4) {
      emptyIndices.add(random.nextInt(mnemonicWords.length));
    }

    for (int i = 0; i < mnemonicWords.length; i++) {
      if (!emptyIndices.contains(i)) {
        controllers[i].text = mnemonicWords[i];
      }
    }
  }

  @override
  void dispose() {
    for (var c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void navigateToIntro() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => Introscreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        navigateToIntro(); // Handle phone back button
        return false; // Prevent default pop
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kblackcolor,
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: kgreencolor),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: navigateToIntro, // Handle top-left back arrow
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
                  'Verify the seed phrase you saved',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 17,
                    color: kwhitecolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  ' Please fill in the missing words to verify you actually kept it somewhere secured.',
                  style: GoogleFonts.poppins(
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
                        itemCount: mnemonicWords.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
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
                                      controller: controllers[index],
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
                const SizedBox(height: 30),
                InkWell(
                  onTap: () {
                    bool isCorrect = true;

                    for (int i in emptyIndices) {
                      if (controllers[i].text.trim() != mnemonicWords[i]) {
                        isCorrect = false;
                        break;
                      }
                    }

                    if (isCorrect) {
                      showCustomSnackBar(
                        context,
                        "Mnemonic verified successfully!",
                      );
                      if (isCorrect) {
                        showCustomSnackBar(
                          context,
                          "Mnemonic verified successfully!",
                        );

                        Future.delayed(const Duration(milliseconds: 800), () {
                          Navigator.of(context).pushAndRemoveUntil(
                            PageRouteBuilder(
                              transitionDuration: const Duration(
                                milliseconds: 600,
                              ),
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      const SetBitcoinWalletPassCodeScreen(),
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    final tween =
                                        Tween(
                                          begin: const Offset(0.0, 1.0),
                                          end: Offset.zero,
                                        ).chain(
                                          CurveTween(curve: Curves.easeInOut),
                                        );
                                    return SlideTransition(
                                      position: animation.drive(tween),
                                      child: FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                    );
                                  },
                            ),
                            (Route<dynamic> route) => false,
                          );
                        });
                      }
                    } else {
                      showCustomSnackBar(
                        context,
                        "Some words are incorrect, try again.",
                      );
                    }
                  },
                  child: customContainer(
                    45,
                    size.width * 0.8,
                    BoxDecoration(
                      color: kgreencolor,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    const Center(
                      child: Text(
                        'Verify',
                        style: TextStyle(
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
