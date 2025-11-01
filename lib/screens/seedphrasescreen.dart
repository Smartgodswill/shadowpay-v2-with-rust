// ignore_for_file: sort_child_properties_last, use_build_context_synchronously

import 'dart:math';

import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/screens/verifymnemonicscreen.dart';
import 'package:ratel_wallet/services/walletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class Proceedscreen extends StatefulWidget {
  const Proceedscreen({super.key});

  @override
  State<Proceedscreen> createState() => _ProceedscreenState();
}

class _ProceedscreenState extends State<Proceedscreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _goToNextPage() {
    if (_currentPage < 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 5),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kblackcolor,
      appBar: AppBar(
        backgroundColor: kblackcolor,
        iconTheme: IconThemeData(color: kwhitecolor),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 90),
                child: SmoothPageIndicator(
                  controller: _pageController,

                  count: 2,
                  effect: ExpandingDotsEffect(
                    activeDotColor: kwhitecolor,
                    dotColor: Colors.grey.shade700,
                    dotHeight: 10,
                    dotWidth: 10,
                    expansionFactor: 3,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 90),
              child: InkWell(
                onTap: () => _goToNextPage(),
                child: Text("Next", style: TextStyle(color: kwhitecolor)),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              physics: NeverScrollableScrollPhysics(),
              controller: _pageController,
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [_buildNextStepPage(), VerifyMnemonicPage()],
            ),
          ),
        ],
      ),
    );
  }





  Widget _buildNextStepPage() {
    final walletProvider = Provider.of<Walletprovider>(context);
    final mnemonic = walletProvider.usersWalletData?.mnemonic ?? "";
    final mnemonicswords = mnemonic.split(" ");
    final size = MediaQuery.of(context).size;

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 10),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Recovery Phrase',
                  style: TextStyle(color: kwhitecolor, fontSize: 20),
                ),
              ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                width: 350,
                child: Padding(
                  padding: EdgeInsets.only(left: 8, right: 8),
                  child: Text(
                    'This is the only way you will be able to recover your account.\nPlease store it somewhere Safe!',
                    style: TextStyle(color: kwhitecolor, fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(8.5),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
              ),
              height: 400,
              width: double.infinity,
              child: GridView.builder(
                itemCount: 12,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisSpacing: 2,
                  childAspectRatio: 3,
                  mainAxisSpacing: 0.5,
                  crossAxisCount: 2,
                ),
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Container(
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 10.5),
                                child: Text(
                                  "${index + 1}",
                                  style: TextStyle(
                                    color: kwhitecolor,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          height: 40,
                          width: 35,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                blurStyle: BlurStyle.solid,
                                color: kgreencolor,
                                blurRadius: 0.5,
                                spreadRadius: 1,
                              ),
                            ],
                            color: kblackcolor,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(30),
                              topLeft: Radius.circular(30),
                            ),
                          ),
                        ),
                        Container(
                          child: Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 2,
                                  left: 20,
                                ),
                                child: Text(
                                  overflow: TextOverflow.ellipsis,
                                  mnemonicswords[index],
                                  style: TextStyle(
                                    color: kwhitecolor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          height: 40,
                          width: 130,
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                blurStyle: BlurStyle.solid,
                                color: kgreycolor,
                                blurRadius: 0.5,
                                spreadRadius: 1,
                              ),
                            ],
                            color: kblackcolor,
                            borderRadius: BorderRadius.only(
                              bottomRight: Radius.circular(30),
                              topRight: Radius.circular(30),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 0),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: InkWell(
                  onTap: () async {
                    final WalletData = await Provider.of<Walletprovider>(
                      listen: false,
                      context,
                    );
                    final mnemonic = WalletData.usersWalletData?.mnemonic ?? "";
                    print(mnemonic);
                    if (mnemonic.isNotEmpty) {
                      Clipboard.setData(ClipboardData(text: mnemonic));
                      showCustomSnackBar(context, "Copied to clipboard!");
                    } else {
                      showCustomSnackBar(context, "No mnemonics found");
                    }
                  },
                  child: customContainer(
                    50,
                    200,
                    BoxDecoration(
                      color: kblackcolor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(Icons.copy, color: kwhitecolor),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Copy to clipboard',
                            style: TextStyle(color: kwhitecolor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: InkWell(
              onTap: () => _goToNextPage(),
              child: customContainer(
                45,
                size.width * 0.8,
                BoxDecoration(
                  color: kgreencolor,
                  borderRadius: BorderRadius.circular(25),
                ),
                Center(
                  child: Text(
                    "I've save it somewhere",
                    style: TextStyle(
                      color: kwhitecolor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
