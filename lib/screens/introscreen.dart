import 'dart:async';
import 'dart:ui';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/screens/createdifferrntwallet.dart';
import 'package:ratel_wallet/screens/seedphrasescreen.dart';
import 'package:ratel_wallet/services/walletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';

class Introscreen extends StatefulWidget {
  const Introscreen({super.key});

  @override
  State<Introscreen> createState() => _IntroscreenState();
}

class _IntroscreenState extends State<Introscreen> {
  final String fullText = "Secure.Private.\nBitcoin made easy.";
  int visibleChars = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  void _startTyping() {
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (visibleChars < fullText.length) {
        setState(() {
          visibleChars++;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    String currentText = fullText.substring(0, visibleChars);

    return Scaffold(
      backgroundColor: kblackcolor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),

           Padding(
  padding: const EdgeInsets.only(top: 20),
  child: Stack(
    alignment: Alignment.centerLeft,
    children: [
      // Gray blurred text underneath
      Transform.translate(
        offset: const Offset(0, 4), // moves it slightly down
        child: Text(
          'Your Bitcoin Silent payment wallet',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 15,
            color: Colors.grey.withOpacity(0.5), // ghost effect
          ),
        ),
      ),
      // Main green text on top
      Text(
        'Your Bitcoin Silent payment wallet',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w500,
          fontSize: 15,
          color: kgreencolor,
        ),
      ),
    ],
  ),
),
            Stack(
              children: [
                ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 5),
                  child: customContainer(
                    size.height / 1.5,
                    size.width,
                    BoxDecoration(color: kblackcolor),
                    SizedBox(),
                  ),
                ),
                Container(
                  height: size.height / 1.5,
                  width: size.width,
                  decoration: BoxDecoration(
                    color: kblackcolor,
                    image: DecorationImage(
                      image: AssetImage('assets/image.png'),
                    ),
                  ),
                ),
                SizedBox(
                  height: size.height / 1.5,
                  width: size.width,
                  child: Column(
                    children: [
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          bottom: 20,
                          right: 16,
                        ),
                        child: RichText(
                          textAlign: TextAlign.start,
                          maxLines: 2,
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 34,
                              height: 1.2,
                              letterSpacing: 0.0,
                            ),
                            children: [
                              TextSpan(
                                text: _getWhitePart(currentText),
                                style: TextStyle(
                                  color: kwhitecolor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              TextSpan(
                                text: _getGrayPart(currentText),
                                style: const TextStyle(
                                  color: Colors.grey,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          bottom: 14,
                          right: 16,
                          top: 25,
                        ),
                        child: RichText(
                          textAlign: TextAlign.start,
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                            children: [
                              TextSpan(
                                text:
                                    "By tapping any button you agree and consent to our ",
                                style: TextStyle(color: Colors.grey),
                              ),
                              TextSpan(
                                text: "Terms of Services ",
                                style: TextStyle(color: Colors.white),
                              ),
                              TextSpan(
                                text: "and ",
                                style: TextStyle(color: Colors.grey),
                              ),
                              TextSpan(
                                text: "Privacy Policy",
                                style: TextStyle(color: kwhitecolor),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Consumer<Walletprovider>(
              builder: (context, walletprovider, state) {
                return GestureDetector(
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>Createdifferentwallet() ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: 20,
                      left: 15,
                      right: 15,
                    ),
                    child: customContainer(
                      size.height / 20,
                      size.width * 0.8,
                      BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: kgreencolor,
                      ),
                      Center(
                        child: walletprovider.isloading
                            ? CircularProgressIndicator(color: kblackcolor)
                            : Text(
                                'Create Wallet',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  height: 1.2,
                                  letterSpacing: 0.0,
                                  color: kwhitecolor,
                                ),
                              ),
                      ),
                    ),
                  ),
                );
              },
            ),
            Padding(
                    padding: const EdgeInsets.only(
                      top: 7,
                      left: 15,
                      right: 15,
                    ),
                    child: customContainer(
                      size.height / 20,
                      size.width * 0.8,
                      BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        color: kgreycolor,
                      ),
                      Center(
                        child: 
                           Text(
                                'Import existing wallet',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  height: 1.2,
                                  letterSpacing: 0.0,
                                  color: kwhitecolor,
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

  String _getWhitePart(String text) {
    const whiteText = "Secure.Private.\nBitcoin";
    if (text.length <= whiteText.length) {
      return text;
    }
    return whiteText;
  }

  String _getGrayPart(String text) {
    const whiteText = "Secure.Private.\nBitcoin";
    if (text.length > whiteText.length) {
      return text.substring(whiteText.length);
    }
    return "";
  }
}
