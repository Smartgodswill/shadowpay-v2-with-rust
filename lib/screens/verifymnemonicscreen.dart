// ignore_for_file: library_private_types_in_public_api

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/services/walletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';

class VerifyMnemonicPage extends StatefulWidget {
  const VerifyMnemonicPage({super.key});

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
    final walletProvider = Provider.of<Walletprovider>(context, listen: false);
    final mnemonic = walletProvider.usersWalletData?.mnemonic ?? "";
    mnemonicWords = mnemonic.split(" ");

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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 30),
            Text(
              'Verify the seed phrase you saved',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                fontSize: 17,
                color: kwhitecolor,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            customContainer(
              size.height * 0.6,
              size.width * 0.9,
              BoxDecoration(color: kblackcolor),
              SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 25),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: mnemonicWords.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisSpacing: 2,
                          mainAxisSpacing: 5,
                          childAspectRatio: 3,
                          crossAxisCount: 2,
                        ),
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                Container(
                                  height: 40,
                                  width: 35,
                                  decoration: BoxDecoration(
                                    color: kblackcolor,
                                    borderRadius: BorderRadius.only(
                                      bottomLeft: Radius.circular(30),
                                      topLeft: Radius.circular(30),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        blurStyle: BlurStyle.solid,
                                        color: kgreencolor,
                                        blurRadius: 0.5,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Text(
                                      "${index + 1}",
                                      style: TextStyle(
                                        color: kwhitecolor,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: kblackcolor,
                                      borderRadius: BorderRadius.only(
                                        bottomRight: Radius.circular(30),
                                        topRight: Radius.circular(30),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          blurStyle: BlurStyle.solid,
                                          color: kgreycolor,
                                          blurRadius: 0.5,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: TextField(
                                        controller: controllers[index],
                                        decoration: InputDecoration(
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.only(
                                            left: 20,
                                            bottom: 10,
                                          ),
                                        ),
                                        style: TextStyle(
                                          color: kwhitecolor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 50),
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
                  // All empty fields are correct
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Mnemonic verified successfully!')),
                  );
                  // You can proceed to the next step, e.g., navigate
                } else {
                  // Some fields are wrong
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Some words are incorrect, try again.'),
                    ),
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
                Center(
                  child: Text(
                    'Verify Mnemonic',
                    style: TextStyle(
                      color: kwhitecolor,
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
    );
  }
}
