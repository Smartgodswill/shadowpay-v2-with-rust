import 'dart:convert';
import 'package:flutter/foundation.dart'; // For debugPrint
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/authenticate/setpasscodescreen.dart';
import 'package:ratel_wallet/authenticate/verifysetpincode.dart';
import 'package:ratel_wallet/customutils/utils.dart'; // Assuming this has decryptData
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/mutliplewallet/BitcoinWallet/verifyphrasescreen.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/screens/introscreen.dart';
import 'package:ratel_wallet/theme/colors.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});
  static Future<Usersdatamodels?> _loadWallet() async {
  final _secureStorage = const FlutterSecureStorage();
  try {
    final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
    if (jsonString == null) {
      return null; // No wallet
    }

    final data = jsonDecode(jsonString);

    // Decrypt sensitive data
    final mnemonic = await decryptData(data['bitcoin_mnemonic']);
    final scanPrivHex = data['scan_priv_encrypted'] != null
        ? await decryptData(data['scan_priv_encrypted'])
        : null;

    final userWallet = Usersdatamodels(
      mnemonic,
      data['bitcoin_address'],
      data['xpub_spend'],
      data['xpub_scan'],
      List<Map<String, dynamic>>.from(data['transaction_history'] ?? []),
      (data['balance_sats'] ?? 0).toString(),
      (data['sp_address'] ?? '').toString(),
      data['network'] ?? 'testnet',
      selectedLanguage: 'en',
      type: WalletType.bitcoin,
      passcode: data['passcode'],

      // CRITICAL: Restore Silent Payment keys
      scanPrivHex: scanPrivHex,
      spendPubHex: data['spend_pub_hex'],  // CORRECT
    );

    return userWallet;
  } catch (e) {
    debugPrint('Wallet load error: $e');
    return null;
  }
}
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Usersdatamodels?>(
      future: _loadWallet(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: ratelLoadingIndicator(color: kgreencolor)),
          );
        }

        final wallet = snapshot.data;

        if (wallet == null) {
          return const Introscreen();
        }
        if (wallet.passcode == null || wallet.passcode!.isEmpty) {
          return SetBitcoinWalletPassCodeScreen(
            walletAddress: wallet.bitcoin_address,
          );
        }

        return VerifysetpincodeScreen(wallet: wallet);
      },
    );
  }
}
