import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Keep if you want optional BLoC
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletAuth/bloc/wallet_auth_bloc.dart'; // Optional now
import 'package:ratel_wallet/bloc/statemanagement/walletcreation/createbitcoinwalllet_bloc.dart'; // For creation state
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/verifyphrasescreen.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';

class BitcoinDisplayRecoveryScreen extends StatefulWidget {
  final Usersdatamodels wallet; // NEW: Pass fresh wallet from creation

  const BitcoinDisplayRecoveryScreen({
    super.key,
    required this.wallet, // Required
  });

  @override
  State<BitcoinDisplayRecoveryScreen> createState() =>
      _BitcoinDisplayRecoveryScreenState();
}

class _BitcoinDisplayRecoveryScreenState
    extends State<BitcoinDisplayRecoveryScreen> {
  @override
  void initState() {
    super.initState();
    // FIXED: No BLoC dispatch—use passed wallet
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kblackcolor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: kgreencolor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: kblackcolor,
      ),
      body: SingleChildScrollView(
        child: _buildWalletUI(widget.wallet, context), // FIXED: Render directly—no BLoC needed for create flow
      ),
    );
  }

  // _buildWalletUI unchanged, but add null-safety
  Widget _buildWalletUI(Usersdatamodels wallet, BuildContext context) {
    final size = MediaQuery.of(context).size;
    final mnemonic = wallet.mnemonic ?? ''; // FIXED: Null-safe
    final mnemonicWords = mnemonic.isNotEmpty ? mnemonic.split(' ') : <String>[]; // FIXED: Safe split

    // FIXED: Guard for empty (show error if no mnemonic)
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
                        color: kgreencolor,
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
                BoxDecoration( // Minor: const for perf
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
                              await Clipboard.setData(ClipboardData(text: mnemonic));
                              showCustomSnackBar(context, tr('copied'));
                            } else {
                              showCustomSnackBar(context, tr('wallet_not_loaded'));
                            }
                          },
                          icon: Icon(Icons.copy_all, color: kwhitecolor),
                        ),
                      ),
                      Text(
                        tr('copy'),
                        style: TextStyle( // Minor: const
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
                style: const TextStyle(
                  fontSize: 12,
                  color: Color.fromARGB(255, 231, 184, 15),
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
                pageBuilder: (_, __, ___) => VerifyMnemonicPage(mnemonic: mnemonic,walletAddress: wallet.bitcoin_address,),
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