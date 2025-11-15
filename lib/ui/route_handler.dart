import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';
import 'package:ratel_wallet/theme/colors.dart';
import 'package:ratel_wallet/ui/splashscreen.dart';

class RouteHandler extends StatelessWidget {
  const RouteHandler({super.key});

  static Future<WalletData?> _loadWallet() async {
    final _secureStorage = const FlutterSecureStorage();
    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) {
        return null;
      }
      final data = jsonDecode(jsonString);
      final mnemonic = await decryptData(data['bitcoin_mnemonic']);
    } catch (e) {
      debugPrint('Wallet load error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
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
          return const Splashscreen();
        }
        if (wallet.passcode == null || wallet.passcode!.isEmpty) {
          return SizedBox();
        }

        return SizedBox();
      },
    );
  }
}
