import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/bitcoinwallet/verifybitcoinmnemonics.dart';

class DisplayBitcoinMnemonics extends StatefulWidget {
  final WalletData walletData;
  const DisplayBitcoinMnemonics({super.key, required this.walletData});

  @override
  State<DisplayBitcoinMnemonics> createState() =>
      _DisplayBitcoinMnemonicsState();
}

class _DisplayBitcoinMnemonicsState extends State<DisplayBitcoinMnemonics> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kblackcolor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: kBtcColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: kblackcolor,
      ),
      body: SingleChildScrollView(child: _buildWalletUI(widget.walletData, context)),
    );
  }

  Widget _buildWalletUI(WalletData wallet, BuildContext context) {
    final size = MediaQuery.of(context).size;
    final mnemonic = wallet.mnemonic ?? '';
    final mnemonicWords = mnemonic.isNotEmpty
        ? mnemonic.split(' ')
        : <String>[]; 

    if (mnemonicWords.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warning, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              tr('no_mnemonic_available'),
              style: GoogleFonts.poppins(color: kwhitecolor, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context), // Back to creation
              child: Text(tr('try_again')),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Row(
            children: [
              Text(
                tr('your_recovery_phrase'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                  height: 1.2,
                  letterSpacing: 0.0,
                  color: kwhitecolor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 19, right: 2),
              child: Text(
                tr('warntext_1'),
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                  height: 1.2,
                  letterSpacing: 0.0,
                  color: kwhitecolor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        SizedBox(
          height: size.height * 0.45,
          width: size.width * 0.95,
          child: GridView.builder(
            itemCount: mnemonicWords.length.clamp(0, 12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: 3.5,
              crossAxisCount: 2,
              crossAxisSpacing: 2,
            ),
            itemBuilder: (context, index) {
              if (index >= mnemonicWords.length) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 8,
                  bottom: 6,
                ),
                child: customContainer(
                  6,
                  30,
                  BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: kBtcColor,
                        spreadRadius: 0.5,
                        blurRadius: 0.5,
                        blurStyle: BlurStyle.solid,
                        offset: Offset.zero,
                      ),
                    ],
                    borderRadius: BorderRadius.circular(15),
                    color: kblackcolor,
                  ),
                  Center(
                    child: Row(
                      children: [
                        const SizedBox(width: 10),
                        Text(
                          '${index + 1}.',
                          style: GoogleFonts.aBeeZee(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            height: 1.2,
                            letterSpacing: 0.0,
                            color: kwhitecolor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          mnemonicWords[index],
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            height: 1.2,
                            letterSpacing: 0.0,
                            color: kwhitecolor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 10, top: 0),
              child: customContainer(
                40,
                130,
                BoxDecoration(
                  color: Color.fromARGB(255, 33, 33, 33),
                  borderRadius: BorderRadius.circular(10),
                ),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(),
                        child: IconButton(
                          onPressed: () async {
                            if (mnemonic.isNotEmpty) {
                              await Clipboard.setData(
                                ClipboardData(text: mnemonic),
                              );
                              showCustomSnackBar(context, tr('copied'));
                            } else {
                              showCustomSnackBar(
                                context,
                                tr('wallet_not_loaded'),
                              );
                            }
                          },
                          icon: Icon(Icons.copy_all, color: kwhitecolor),
                        ),
                      ),
                      Text(
                        tr('copy'),
                        style: TextStyle(
                          // Minor: const
                          color: kwhitecolor,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 20),
              child: Icon(Icons.error_outline, color: Colors.red),
            ),
          ],
        ),
        const SizedBox(height: 2),
        customContainer(
          80,
          size.width * 0.9,
          BoxDecoration(
            color: kblackcolor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.red),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text(
                tr('warntext_2'),
                style: TextStyle(
                  fontSize: 12,
                  color: kwhitecolor,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        InkWell(
          onTap: () {
            if (mnemonicWords.isEmpty) {
              showCustomSnackBar(context, tr('Incorrect_passcode_text'));
              return;
            }
            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 600),
                pageBuilder: (_, __, ___) => VerifyBitcoinMnemonics(mnemonic: mnemonic, walletAddress:wallet.address),
                transitionsBuilder: (_, animation, __, child) {
                  final tween = Tween(
                    begin: const Offset(0, 1),
                    end: Offset.zero,
                  ).chain(CurveTween(curve: Curves.easeOutCubic));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
              ),
            );
          },
          child: customContainer(
            45,
            size.width * 0.8,
            BoxDecoration(
              color: kBtcColor,
              borderRadius: BorderRadius.circular(30),
            ),
            Center(
              child: Text(
                tr("I've_saved_my_phrases"),
                style: TextStyle(color: kwhitecolor),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
