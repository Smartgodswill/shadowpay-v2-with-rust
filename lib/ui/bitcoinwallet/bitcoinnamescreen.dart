import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/statemanagement/bitcoinstatemanagement/bloc/bitcoin_wallet_bloc.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ratel_wallet/ui/bitcoinwallet/displaybitcoinmnemonics.dart';

class BitcoinNameWalletScreen extends StatefulWidget {
  const BitcoinNameWalletScreen({super.key});

  @override
  State<BitcoinNameWalletScreen> createState() =>
      _BitcoinNameWalletScreenState();
}

class _BitcoinNameWalletScreenState extends State<BitcoinNameWalletScreen> {
  final TextEditingController _nameController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: kblackcolor,
      body: BlocConsumer<BitcoinWalletBloc, BitcoinWalletState>(
        listener: (context, state) {
          if (state is CreateBitcoinErrorState) {
            debugPrint("An Error occured in your bloc ${state.message}");
            showCustomSnackBar(context, "${state.message}");
          } else if (state is CreateBitcoinsuccessState) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) {
                  return DisplayBitcoinMnemonics(walletData: state.walletData);
                },
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is CreateBitcoinLoadingState;
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 90),
                
                SizedBox(height: 20),
                Text(
                  'Name your ${WalletType.bitcoin.name} Wallet',
                  style: GoogleFonts.aBeeZee(color: kwhitecolor, fontSize: 25),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 23, right: 5),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 370,
                      child: Text(
                        'In NoNetPay Wallet you can name your wallet this allow us to easily keep tracks of all your mutliple created wallet',
                        style: GoogleFonts.poppins(
                          color: kgreycolor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 25),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: TextFormField(
                      cursorColor: kBtcColor, 

                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'My wallet',
                      filled: true,
                      fillColor: Colors.grey[900],
                      hintStyle: TextStyle(color: kgreycolor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: kBtcColor, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide(color: kBtcColor, width: 2),
                      ),
                    ),
                    style: TextStyle(color: kwhitecolor),
                  ),
                ),
                SizedBox(height: 330),
                InkWell(
                  onTap: () async {
                    if (_nameController.text.isNotEmpty) {
                      final bloc = context.read<BitcoinWalletBloc>();
                      bloc.add(
                        CreatebitcoinWalletEvent(
                          Network.Testnet,
                          _nameController.text,
                          WalletType.bitcoin,
                        ),
                      );
                    } else {
                      showCustomSnackBar(
                        context,
                        "Please input a wallet name ",
                      );
                    }
                  },
                  child: customContainer(
                    40,
                    size.width * 0.8,
                    BoxDecoration(
                      color: kBtcColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    Center(
                      child: isLoading
                          ? Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ratelLoadingIndicator(color: kwhitecolor),
                          )
                          : Text(
                              'Create my seed phrase',
                              style: TextStyle(color: kwhitecolor),
                            ),
                    ),
                  ),
                ),
                Text('OR', style: TextStyle(color: kwhitecolor)),
                SizedBox(height: 5),
                customContainer(
                  40,
                  size.width * 0.8,
                  BoxDecoration(
                    color: kgreycolor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  Center(
                    child: Text(
                      'Import and existing  wallet ',
                      style: TextStyle(color: kwhitecolor),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
