import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/bitcoindisplayscreen.dart';
import 'package:ratel_wallet/services/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:bdk_flutter/bdk_flutter.dart';

class Namebitcoinwalletscreen extends StatefulWidget {
  const Namebitcoinwalletscreen({super.key});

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
    final bitcoinWalletProvider = Provider.of<Walletprovider>(context);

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
      body: SingleChildScrollView(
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
            const Padding(
              padding: EdgeInsets.all(15.0),
              child: Text(
                'In ShadowPay Wallet, you can name your Bitcoin wallet. This helps you easily identify and manage multiple wallets within the app.',
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: TextField(
                  controller: _walletNameController,
                  decoration: InputDecoration(
                    hintText: 'Enter wallet name (e.g. My BTC Wallet)',
                    hintStyle: TextStyle(color: kgreycolor),
                    filled: true,
                    fillColor: Colors.black87,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0),
                      borderSide: BorderSide(color: kgreencolor, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
                      borderSide: BorderSide(color: kgreencolor, width: 2.0),
                    ),
                  ),
                  style: TextStyle(color: kwhitecolor),
                  cursorColor: kgreencolor,
                ),
              ),
            ),
            const SizedBox(height: 60),
            InkWell(
              onTap: () async {
                final walletName = _walletNameController.text.trim();

                if (walletName.isEmpty) {
                  showCustomSnackBar(context, "Please enter a wallet name.");
                  return;
                }

                await bitcoinWalletProvider.createWallet(
                  network: Network.Testnet,
                  walletName: walletName,
                );

                if (bitcoinWalletProvider.usersWalletData != null) {
                  showCustomSnackBar(
                    context,
                    "Wallet $walletName created successfully!",
                  );
                  _walletNameController.clear();

                  Navigator.push(
                    context,
                    PageRouteBuilder(
                      transitionDuration: const Duration(milliseconds: 600),
                      pageBuilder: (_, __, ___) =>
                          const BitcoinDisplayRecoveryScreen(),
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
                } else {
                  showCustomSnackBar(context, "Failed to create wallet.");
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
                  child: bitcoinWalletProvider.isloading
                      ? ratelLoadingIndicator(size: 35)
                      : Text(
                          'Create my recovery phrase',
                          style: TextStyle(color: kwhitecolor, fontSize: 15),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text('OR', style: TextStyle(color: kgreycolor, fontSize: 15)),
            const SizedBox(height: 2),
            InkWell(
              onTap: () async {},

              child: customContainer(
                45,
                size.width * 0.8,
                BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: const Color.fromARGB(255, 120, 115, 115),
                ),
                Center(
                  child: Text(
                    'Import an existing wallet',
                    style: TextStyle(color: kwhitecolor, fontSize: 15),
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
