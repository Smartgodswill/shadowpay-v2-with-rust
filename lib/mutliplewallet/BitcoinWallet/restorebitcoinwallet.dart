import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/authenticate/setpasscodescreen.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletcreation/bloc/createbitcoinwalllet_bloc.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';

class Restorebitcoinwallet extends StatefulWidget {
  const Restorebitcoinwallet({super.key});

  @override
  State<Restorebitcoinwallet> createState() => _RestorebitcoinwalletState();
}

class _RestorebitcoinwalletState extends State<Restorebitcoinwallet> {
  int wordCount = 12;
  late List<String> mnemonicWords;
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    mnemonicWords = List.filled(wordCount, '');
    _controllers = List.generate(wordCount, (_) => TextEditingController());
  }

  void updateWordCount(int count) {
    setState(() {
      wordCount = count;
      if (mnemonicWords.length < count) {
        mnemonicWords.addAll(List.filled(count - mnemonicWords.length, ''));
        _controllers.addAll(
          List.generate(
            count - _controllers.length,
            (_) => TextEditingController(),
          ),
        );
      } else if (mnemonicWords.length > count) {
        mnemonicWords = mnemonicWords.sublist(0, count);
        _controllers = _controllers.sublist(0, count);
      }
    });
  }

  // NEW: Helper to auto-fill from pasted phrase
  void _autoFillFromPaste(String pastedText, int startIndex) {
    final words = pastedText
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return;

    setState(() {
      // Fill from startIndex onwards, up to wordCount
      for (int i = 0; i < words.length && (startIndex + i) < wordCount; i++) {
        final index = startIndex + i;
        mnemonicWords[index] = words[i].trim();
        _controllers[index].text = mnemonicWords[index];
      }
      // Clear any excess if pasted more words than slots
      for (int i = startIndex + words.length; i < wordCount; i++) {
        if (mnemonicWords[i].isNotEmpty) {
          mnemonicWords[i] = '';
          _controllers[i].clear();
        }
      }
    });
  }

  @override
  void dispose() {
    for (var ctrl in _controllers) ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return BlocListener<CreatebitcoinwallletBloc, CreatebitcoinwallletState>(
      listener: (context, state) {
        if (state is CreatebitcoinwallletLoadingState) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) =>
                Center(child: ratelLoadingIndicator(color: kgreencolor)),
          );
        } else if (state is CreatebitcoinwallletSuccessState) {
          Navigator.pop(context);
          showCustomSnackBar(context, "Wallet restored successfully!");

          Navigator.pushAndRemoveUntil(
            context,
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => SetBitcoinWalletPassCodeScreen(
                walletAddress: state.walletData.bitcoin_address,
              ),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    const begin = Offset(1.0, 0.0);
                    const end = Offset.zero;
                    const curve = Curves.ease;
                    final tween = Tween(
                      begin: begin,
                      end: end,
                    ).chain(CurveTween(curve: curve));
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
              transitionDuration: const Duration(milliseconds: 400),
            ),
            (route) => false,
          );
        } else if (state is CreatebitcoinwallletFailureState) {
          Navigator.pop(context); // remove loading dialog if any
          showCustomSnackBar(
            context,
            "Failed to restore wallet: ${state.message}",
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: kblackcolor,
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: kgreencolor),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.pop(context),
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
                  'Import your already existing\nBitcoin wallet',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 17,
                    color: kwhitecolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Please fill in the empty fields with your seed phrases and get back your wallet automatically.',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                    color: kgreycolor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                // Word count selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [12, 18, 24].map((count) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ChoiceChip(
                        label: Text("$count words"),
                        selected: wordCount == count,
                        selectedColor: kgreencolor,
                        backgroundColor: kblackcolor,
                        labelStyle: TextStyle(
                          color: wordCount == count ? kblackcolor : kwhitecolor,
                        ),
                        onSelected: (_) => updateWordCount(count),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 15),
                customContainer(
                  size.height * 0.5,
                  size.width * 0.9,
                  BoxDecoration(color: kblackcolor),
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: wordCount,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisSpacing: 2,
                              mainAxisSpacing: 8,
                              childAspectRatio: 3,
                              crossAxisCount: 2,
                            ),
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(6.0),
                            child: Container(
                              height: 45,
                              decoration: BoxDecoration(
                                color: kblackcolor,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: kgreencolor.withOpacity(0.6),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const SizedBox(width: 12),
                                  Text(
                                    "${index + 1}.",
                                    style: TextStyle(
                                      color: kwhitecolor,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: _controllers[index],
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
                                      // FIXED: Enhanced onChanged for paste detection and auto-fill
                                      onChanged: (value) {
                                        mnemonicWords[index] = value.trim();
                                        // NEW: Check if pasted text contains spaces (full phrase)
                                        if (value.contains(' ')) {
                                          _autoFillFromPaste(value, index);
                                        }
                                        setState(() {});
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
                const SizedBox(height: 30),
                InkWell(
                  onTap: () {
                    final mnemonic = mnemonicWords
                        .where((word) => word.isNotEmpty)
                        .join(' ');

                    if (![12, 18, 24].contains(mnemonicWords.length) ||
                        mnemonicWords.any((word) => word.isEmpty)) {
                      showCustomSnackBar(
                        context,
                        "Please fill all seed words correctly.",
                      );
                      return;
                    }
                    context.read<CreatebitcoinwallletBloc>().add(
                      RestoreBitcoinWalletEvent(
                        mnemonic: mnemonic,
                        network: Network.Bitcoin,
                        passphrase: '',
                        walletType: WalletType.bitcoin,
                      ),
                    );
                  },
                  child: customContainer(
                    40,
                    size.width * 0.8,
                    BoxDecoration(
                      color: kgreencolor,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    const Center(
                      child: Text(
                        'Restore wallet',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
