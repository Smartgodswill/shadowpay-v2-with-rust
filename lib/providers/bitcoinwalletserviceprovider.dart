import 'dart:convert';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/rust_bridgecreationwallet.dart';

enum WalletType { bitcoin, lightning, trx, cngn }

extension WalletTypeExtension on WalletType {
  String get name {
    switch (this) {
      case WalletType.bitcoin:
        return 'bitcoin';
      case WalletType.lightning:
        return 'lightning';
      case WalletType.trx:
        return 'trx';
      case WalletType.cngn:
        return 'cngn';
    }
  }

  static WalletType fromString(String type) {
    switch (type.toLowerCase()) {
      case 'bitcoin':
        return WalletType.bitcoin;
      case 'lightning':
        return WalletType.lightning;
      case 'trx':
        return WalletType.trx;
      case 'cngn':
        return WalletType.cngn;
      default:
        return WalletType.bitcoin; 
    }
  }
}

/*class Walletprovider with ChangeNotifier {
  bool _isloading = false;
  bool get isloading => _isloading;

  Usersdatamodels? _usersWalletData;
  Usersdatamodels? get usersWalletData => _usersWalletData;

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  String _selectedLang = 'en';
  String get selectedLang => _selectedLang;

  void setSelectedLang(String lang) {
    _selectedLang = lang;
    notifyListeners();
  }

  Future<void> createBitcoinWallet({
    required Network network,
    String? walletName,
    WalletType walletType = WalletType.bitcoin,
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

      final walletdata = await spWallet.createBitcoinWallet(
        mnemonic: mnemonic,
        network: network,
        type: walletType,
      );
      debugPrint('Wallet data response: $walletdata');

      _usersWalletData = Usersdatamodels(
        walletdata['mnemonic'],
        walletdata['bitcoin_address'],
        walletdata['xpub_spend'],
        walletdata['xpub_scan'],
        walletdata['transaction_history'] as List<Map<String, dynamic>>,
        walletdata['balance_sats'].toString(),
        walletdata['sp_address'].toString(),
        walletdata['network'],
        selectedLanguage: _selectedLang,
        type: walletType,
      );

      List<Map<String, dynamic>> wallets = await _readWalletsSafely();

      final newWallet = {
        "name": walletName ?? "Unnamed Wallet",
        "type": walletType.name,
        "mnemonic": encryptMnemonic(mnemonic, secretKey),
        "address": walletdata['bitcoin_address'],
        "bitcoin_bal": walletdata['balance_sats']
            .toString(),
        "network": walletdata['network'],
        "sp_address": walletdata['sp_address'].toString(),
        "xpub_spend": walletdata['xpub_spend'],
        "xpub_scan": walletdata['xpub_scan'],
        "passcode": walletdata['passcode'],
        "selectedLanguage": _selectedLang,
      };

      wallets.add(newWallet);
      debugPrint("New wallet added: $newWallet");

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

  Future<void> setWalletPasscode(String walletAddress, String passcode) async {
    List<Map<String, dynamic>> wallets = await _readWalletsSafely();

    bool updated = false;
    for (var wallet in wallets) {
      if (wallet['address'] == walletAddress) {
        wallet['passcode'] = passcode;
        updated = true;
        break;
      }
    }

    if (updated) {
      await _secureStorage.write(key: 'wallets', value: jsonEncode(wallets));
      if (_usersWalletData?.bitcoin_address == walletAddress) {
        _usersWalletData = _usersWalletData!.copyWith(passcode: passcode);
      }
    }
    notifyListeners();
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

  Future<String?> getWalletPasscode(String walletAddress) async {
    final wallets = await getSavedWallets();
    final wallet = wallets.firstWhere(
      (w) => w['address'] == walletAddress,
      orElse: () => <String, dynamic>{},
    );
    return wallet['passcode'] as String?;
  }

  Future<List<Map<String, dynamic>>> _readWalletsSafely() async {
    final stored = await _secureStorage.read(key: 'wallets');
    if (stored == null || stored.isEmpty) return [];

    final decoded = jsonDecode(stored);
    final List<Map<String, dynamic>> wallets = [];

    if (decoded is List) {
      for (var item in decoded) {
        if (item is Map<String, dynamic>) {
          wallets.add(item);
        } else if (item is String) {
          try {
            final parsed = jsonDecode(item);
            if (parsed is Map<String, dynamic>) wallets.add(parsed);
          } catch (_) {
            debugPrint('Skipped malformed wallet entry');
          }
        }
      }
    } else if (decoded is Map<String, dynamic>) {
      wallets.add(decoded);
    } else if (decoded is String) {
      try {
        final parsed = jsonDecode(decoded);
        if (parsed is Map<String, dynamic>) wallets.add(parsed);
      } catch (_) {}
    }

    await _secureStorage.write(key: 'wallets', value: jsonEncode(wallets));
    return wallets;
  }

  Future<void> enableBiometricAuth(String walletAddress) async {
    final wallets = await getSavedWallets();
    for (var wallet in wallets) {
      if (wallet['address'] == walletAddress) {
        wallet['isBiometricEnabled'] = true;
        break;
      }
    }
    await _secureStorage.write(key: 'wallets', value: jsonEncode(wallets));
    notifyListeners();
  }

  Future<bool> isBiometricEnabled(String walletAddress) async {
    final wallets = await getSavedWallets();
    final wallet = wallets.firstWhere(
      (w) => w['address'] == walletAddress,
      orElse: () => {},
    );
    return wallet['isBiometricEnabled'] == true;
  }

  /// Restore existing wallet from mnemonic
  Future<void> restoreWallet({
    required Network network,
    required String mnemonic,
    String passphrase = "",
    String? walletName,
    WalletType walletType = WalletType.bitcoin,
  }) async {
    _isloading = true;
    notifyListeners();

    try {
      const secretKey = "ShadowPayKey@2025";
      final spWallet = SpWallet();

      final walletData = await spWallet.restoreBitcoinWallet(
        network: network,
        mnemonic: mnemonic,
        passphrase: passphrase,
      );

      debugPrint('Restored wallet data: $walletData');

      _usersWalletData = Usersdatamodels(
        walletData['mnemonic'],
        walletData['bitcoin_address'],
        walletData['xpub_spend'],
        walletData['xpub_scan'],
        List<Map<String, dynamic>>.from(walletData['transaction_history']),
        walletData['balance_sats'].toString(),
        walletData['sp_address'].toString(),
        walletData['network'],
        selectedLanguage: _selectedLang,
        type: walletType,
      );

      List<Map<String, dynamic>> wallets = await _readWalletsSafely();

      final newWallet = {
        "name": walletName ?? "Restored Wallet",
        "type": walletType.name,
        "mnemonic": encryptMnemonic(mnemonic, secretKey),
        "address": walletData['bitcoin_address'],
        "balance": walletData['balance_sats'].toString(),
        "network": walletData['network'],
        "sp_address": walletData['sp_address'].toString(),
        "xpub_spend": walletData['xpub_spend'],
        "xpub_scan": walletData['xpub_scan'],
        "selectedLanguage": _selectedLang,
      };

      final index = wallets.indexWhere(
        (w) => w['address'] == walletData['bitcoin_address'],
      );
      if (index >= 0) {
        wallets[index] = newWallet;
        debugPrint('Wallet updated: ${walletData['bitcoin_address']}');
      } else {
        wallets.add(newWallet);
        debugPrint('Wallet restored: ${walletData['bitcoin_address']}');
      }

      await _secureStorage.write(key: 'wallets', value: jsonEncode(wallets));
    } catch (e, stack) {
      debugPrint("Wallet restoration failed: $e");
      debugPrint(stack.toString());
      _usersWalletData = null;
    } finally {
      _isloading = false;
      notifyListeners();
    }
  }

  Future<void> loadLastWallet() async {
  final wallets = await getSavedWallets();
  if (wallets.isNotEmpty) {
    _usersWalletData = Usersdatamodels.fromMap(wallets.last);
  } else {
    _usersWalletData = null;
  }
  notifyListeners();
}

Future<Map<String, dynamic>?> getWalletByAddress(String walletAddress) async {
    final wallets = await getSavedWallets();
    try {
      return wallets.firstWhere((wallet) => wallet['address'] == walletAddress);
    } catch (e) {
      return null; 
    }
  }

  Future<void> createLigteningWallet({
    String? walletName,
    WalletType walletType = WalletType.bitcoin,
  }) async {}

  Future<void> createingCngnWallet({
    String? walletName,
    WalletType walletType = WalletType.bitcoin,
  }) async {}

  Future<void> createTrxgWallet({
    String? walletName,
    WalletType walletType = WalletType.bitcoin,
  }) async {}
}*/
