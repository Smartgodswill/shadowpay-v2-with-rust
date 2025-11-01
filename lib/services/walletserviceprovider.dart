import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/rust_bridge.dart';

class Walletprovider with ChangeNotifier {
  bool _isloading = false;
  bool get isloading => _isloading;

  Usersdatamodels? _usersWalletData;
  Usersdatamodels? get usersWalletData => _usersWalletData;

  Future<void> createWallet({required Network network}) async {
    _isloading = true;
    notifyListeners();
    try {
      final mnemonicObj = await Mnemonic.create(WordCount.Words12);
      final mnemonic = mnemonicObj.asString();
      print('Generated mnemonic: $mnemonic');

      final spWallet = SpWallet();

      // Use Future to not block UI
      final silentResult = await Future(
        () =>
            spWallet.generateSilentAddress(mnemonic: mnemonic, isTestnet: true),
      );
      print('Silent address result: $silentResult');

      final walletdata = await Future(
        () => spWallet.createWallet(mnemonic: mnemonic, network: network),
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
    } catch (e) {
      debugPrint("Wallet creation failed: $e");
      _usersWalletData = null;
    } finally {
      _isloading = false;
      notifyListeners();
    }
  }
}
