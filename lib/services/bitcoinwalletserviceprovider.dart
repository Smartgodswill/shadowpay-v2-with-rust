import 'dart:convert';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/rust_bridge.dart';

class Walletprovider with ChangeNotifier {
  bool _isloading = false;
  bool get isloading => _isloading;

  Usersdatamodels? _usersWalletData;
  Usersdatamodels? get usersWalletData => _usersWalletData;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  Future<void> createWallet({
    required Network network,
    String? walletName,
    String walletType = 'bitcoin',
  }) async {
    _isloading = true;
    notifyListeners();

    try {
      const secretKey = "ShadowPayKey@2025";
      final mnemonicObj = await Mnemonic.create(WordCount.Words12);
      final mnemonic = mnemonicObj.asString();
      debugPrint('Generated mnemonic: $mnemonic');

      final spWallet = SpWallet();

      final silentResult = await spWallet.generateSilentAddress(
        mnemonic: mnemonic,
        isTestnet: true,
      );
      debugPrint('Silent address result: $silentResult');

      final walletdata = await spWallet.createWallet(
        mnemonic: mnemonic,
        network: network,
      );
      debugPrint('Wallet data response: $walletdata');

      _usersWalletData = Usersdatamodels(
        walletdata['mnemonic'],
        walletdata['bitcoin_address'],
        walletdata['xpub_spend'],
        walletdata['xpub_scan'],
        walletdata['transaction_history'],
        walletdata['balance_sats'].toString(),
        walletdata['sp_address'].toString(),
        walletdata['network'],
      );

      debugPrint('User wallet data: $_usersWalletData');

      final existingWalletsJson = await _secureStorage.read(key: 'wallets');
      List<Map<String, dynamic>> wallets = [];

      if (existingWalletsJson != null) {
        wallets = List<Map<String, dynamic>>.from(
          jsonDecode(existingWalletsJson),
        );
      }

      final newWallet = {
        "name": walletName ?? "Unnamed Wallet",
        "type": walletType,
        "mnemonic": encryptMnemonic(mnemonic, secretKey),
        "address": walletdata['bitcoin_address'],
        "balance": walletdata['balance_sats'].toString(),
        "network": walletdata['network'],
        "sp_address": walletdata['sp_address'].toString(),
        "xpub_spend": walletdata['xpub_spend'],
        "xpub_scan": walletdata['xpub_scan'],
      };
      print(newWallet);
      wallets.add(newWallet);

      await _secureStorage.write(key: 'wallets', value: jsonEncode(wallets));
      debugPrint("Wallet saved securely: ${newWallet['name']}");
    } catch (e, stack) {
      debugPrint("Wallet creation failed: $e");
      debugPrint(stack.toString());
      _usersWalletData = null;
    } finally {
      _isloading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> getSavedWallets() async {
    final walletsJson = await _secureStorage.read(key: 'wallets');
    if (walletsJson == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(walletsJson));
  }

  Future<void> clearWallets() async {
    await _secureStorage.delete(key: 'wallets');
    notifyListeners();
  }
}
