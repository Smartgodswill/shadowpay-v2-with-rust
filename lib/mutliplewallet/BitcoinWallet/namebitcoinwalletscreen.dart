import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletAuth/bloc/wallet_auth_bloc.dart';
import 'package:ratel_wallet/bloc/statemanagement/walletcreation/bloc/createbitcoinwalllet_bloc.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/bitcoindisplayscreen.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/restorebitcoinwallet.dart';
import 'package:ratel_wallet/mutliplewallet/CngnWallet/cngndisplayrecoveryscreen.dart';
import 'package:ratel_wallet/mutliplewallet/LigteninWallet/ligteningdisplayscreen.dart';
import 'package:ratel_wallet/mutliplewallet/TrXWallet/trondisplayrecoveryscreen.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:bdk_flutter/bdk_flutter.dart';

class Namebitcoinwalletscreen extends StatefulWidget {
  final WalletType type;
  const Namebitcoinwalletscreen({super.key, required this.type});

  @override
  State<Namebitcoinwalletscreen> createState() =>
      _NamebitcoinwalletscreenState();
}

class _NamebitcoinwalletscreenState extends State<Namebitcoinwalletscreen> {
  final TextEditingController _walletNameController = TextEditingController();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kblackcolor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: kgreencolor),
        backgroundColor: kblackcolor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: BlocConsumer<CreatebitcoinwallletBloc, CreatebitcoinwallletState>(
        listener: (context, state) {
          if (state is CreatebitcoinwallletFailureState) {
            print(state.message);
            showCustomSnackBar(context, state.message);
          } else if (state is CreatebitcoinwallletSuccessState) {
            final walletCreatedText = tr("wallet_created_success_text");
            showCustomSnackBar(
              context,
              '$walletCreatedText ${_walletNameController.text.trim()}',
            );
            _walletNameController.clear();

            Widget screen;
            switch (widget.type) {
              case WalletType.bitcoin:
                screen =  BitcoinDisplayRecoveryScreen(wallet:state.walletData ,);
                break;
              case WalletType.lightning:
                screen = const LigteningDisplayScreen();
                break;
              case WalletType.trx:
                screen = const TronDisplayRecoveryScreen();
                break;
              case WalletType.cngn:
                screen = const CngnDisplayRecoveryScreen();
                break;
            }

            Navigator.push(
              context,
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 600),
                pageBuilder: (_, __, ___) => screen,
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
          }
        },
        builder: (context, state) {
          final isLoading = state is CreatebitcoinwallletLoadingState;

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    customContainer(
                      300,
                      size.width,
                      BoxDecoration(
                        image: const DecorationImage(
                          image: AssetImage('assets/createwallet.png'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Text(
                    tr("namewallet_description"),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: TextField(
                      controller: _walletNameController,
                      decoration: InputDecoration(
                        hintText: tr('hint_text'),
                        hintStyle: TextStyle(color: kgreycolor),
                        filled: true,
                        fillColor: Colors.black87,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(
                            color: kgreencolor,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20.0),
                          borderSide: BorderSide(
                            color: kgreencolor,
                            width: 2.0,
                          ),
                        ),
                      ),
                      style: TextStyle(color: kwhitecolor),
                      cursorColor: kgreencolor,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                InkWell(
                  onTap: () {
                    final walletName = _walletNameController.text.trim();
                    if (walletName.isEmpty) {
                      showCustomSnackBar(
                        context,
                        tr('please_enter_wallet_name'),
                      );
                      return;
                    }

                    // Dispatch the appropriate BLoC event
                    final bloc = context.read<CreatebitcoinwallletBloc>();
                    switch (widget.type) {
                      case WalletType.bitcoin:
                        bloc.add(
                          CreateBitcoinWalletEvent(
                            walletType: WalletType.bitcoin,
                            network: Network.Testnet,
                          ),
                        );
                        break;
                      case WalletType.lightning:
                        bloc.add(
                          CreateBitcoinWalletEvent(
                            walletType: WalletType.lightning,
                            network: Network.Testnet,
                          ),
                        );
                        break;
                      case WalletType.cngn:
                        bloc.add(
                          CreateBitcoinWalletEvent(
                            walletType: WalletType.cngn,
                            network: Network.Testnet,
                          ),
                        );
                        break;
                      case WalletType.trx:
                        bloc.add(
                          CreateBitcoinWalletEvent(
                            walletType: WalletType.trx,
                            network: Network.Testnet,
                          ),
                        );
                        break;
                    }
                  },
                  child: customContainer(
                    45,
                    size.width * 0.8,
                    BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: kgreencolor,
                    ),
                    Center(
                      child: isLoading
                          ? ratelLoadingIndicator(size: 35)
                          : Text(
                              tr('create_my_recovery_phrase'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tr("or"),
                  style: TextStyle(color: kgreycolor, fontSize: 15),
                ),
                const SizedBox(height: 2),
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => Restorebitcoinwallet(),
                      ),
                    );
                  },
                  child: customContainer(
                    45,
                    size.width * 0.8,
                    BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: const Color.fromARGB(255, 120, 115, 115),
                    ),
                    Center(
                      child: Text(
                        tr('importexisting_text'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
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
    );
  }
}
