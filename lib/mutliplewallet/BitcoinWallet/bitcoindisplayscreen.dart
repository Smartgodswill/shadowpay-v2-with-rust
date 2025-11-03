import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/verifyphrasescreen.dart';
import 'package:ratel_wallet/services/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';

class BitcoinDisplayRecoveryScreen extends StatefulWidget {
  const BitcoinDisplayRecoveryScreen({super.key});

  @override
  State<BitcoinDisplayRecoveryScreen> createState() =>
      _BitcoinDisplayRecoveryScreenState();
}

class _BitcoinDisplayRecoveryScreenState
    extends State<BitcoinDisplayRecoveryScreen> {
      
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bitcoinWalletProvider = Provider.of<Walletprovider>(context);
     String mnemonics =
                      bitcoinWalletProvider.usersWalletData!.mnemonic;
                  final mnemonicWords = mnemonics.split(" ");

    return Scaffold(
      backgroundColor: kblackcolor,
      appBar: AppBar(
        leading: IconButton(
          icon:  Icon(Icons.arrow_back_ios_new,color: kgreencolor,),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: kblackcolor,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: Row(
                children: [
                  Text(
                    'Your Recovery Phrase',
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
            SizedBox(height: 10),
            /* Padding(
              padding: const EdgeInsets.only(left: 20,right: 20),
              child: Text(
                'Do well to write down your recovery phrase and keep it in a safe place. This phrase is crucial for recovering your Bitcoin wallet in case you lose access to your device or need to reinstall the app. Never share your recovery phrase with anyone, as it grants full access to your funds.',
                style: GoogleFonts.aBeeZee(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  height: 1.2,
                  letterSpacing: 0.0,
                  color: kwhitecolor,
                ),
              ),
            ),*/
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 19),
                  child: Text(
                    'Do not share this if you do you loss your funds',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      height: 1.2,
                      letterSpacing: 0.0,
                      color: kwhitecolor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 25),
            SizedBox(
              height: 365,
              child: GridView.builder(
                itemCount: 12,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  childAspectRatio: 3.5,
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                 
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: customContainer(
                      7,
                      40,
                      BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: kgreencolor,
                            spreadRadius: 0.5,
                            blurRadius: 0.5,
                            blurStyle: BlurStyle.solid,
                            offset: Offset(0, 0),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(20),
                        color: kblackcolor,
                      ),
                      Center(
                        child: Row(
                          children: [
                            SizedBox(width: 20),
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
                            SizedBox(width: 10),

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
                  padding: const EdgeInsets.only(right: 10),
                  child: customContainer(
                    40,
                    130,
                    BoxDecoration(
                      color: const Color.fromARGB(255, 33, 33, 33),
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
                                final mnemonic =
                                    bitcoinWalletProvider
                                        .usersWalletData
                                        ?.mnemonic ??
                                    "";
                                if (mnemonic.isNotEmpty) {
                                  await Clipboard.setData(
                                    ClipboardData(text: mnemonic),
                                  );
                                  showCustomSnackBar(
                                    context,
                                    "Recovery phrase copied",
                                  );
                                }
                              },
                              icon: Icon(Icons.copy_all, color: kwhitecolor),
                            ),
                          ),
                          Text(
                            'Copy',
                            style: TextStyle(color: kwhitecolor, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 3),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 20),
                  child: Icon(Icons.warning_amber_sharp, color: Colors.red),
                ),
              ],
            ),
            SizedBox(height: 2),
            customContainer(
              80,
              size.width * 0.9,
              BoxDecoration(color: kblackcolor),
              Center(
                child: Text(
                  'Do well to write down your recovery phrase and keep it in a safe place. This phrase is crucial for recovering your Bitcoin wallet and funds in case you lose access to your device or need to reinstall the app.',
                  style: TextStyle(
                    color: const Color.fromARGB(255, 231, 184, 15),
                  ),
                ),
              ),
            ),
            SizedBox(height: 60),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    transitionDuration: const Duration(milliseconds: 600),
                    pageBuilder: (_, __, ___) => VerifyMnemonicPage(mnemonic:mnemonics ,),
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
                  color: kgreencolor,
                  borderRadius: BorderRadius.circular(30),
                ),
                Center(
                  child: Text(
                    "I've saved my phrases",
                    style: TextStyle(color: kwhitecolor),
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
