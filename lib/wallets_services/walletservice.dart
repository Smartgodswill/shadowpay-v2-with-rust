import 'dart:convert';
import 'dart:io';
import 'package:bdk_flutter/bdk_flutter.dart';
import '../bridge_definition.dart';

class SpWallet {
  late final Ratelwallet _api;
  static Blockchain? _electrumBlockchain;
  SpWallet(this._api);

  Future<bool> _isOnline() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<Blockchain> initBlockchain(Network network) async {
    if (_electrumBlockchain != null) return _electrumBlockchain!;

    final servers = network == Network.Bitcoin
        ? [
            'ssl://electrum1.bluewallet.io:443',
            'ssl://electrum2.bluewallet.io:443',
          ]
        : [
            'ssl://electrum.blockstream.info:60002',
            'ssl://tn.not.fyi:55002',
          ];

    for (final server in servers) {
      try {
        print('Trying Electrum: $server');
        final bc = await Blockchain.create(
          config: BlockchainConfig.electrum(
            config: ElectrumConfig(
              url: server,
              retry: 0,
              timeout: 3,
              stopGap: 1,
              validateDomain: false,
            ),
          ),
        );
        _electrumBlockchain = bc;
        return bc;
      } catch (_) {
        print('Failed Electrum server: $server');
      }
    }

    throw Exception("Electrum connection failed");
  }

  Future<Map<String, dynamic>> createBitcoinWallet(Network network) async {
    final isOnline = await _isOnline();
    Map<String, dynamic> walletData;

    if (isOnline) {
      try {
        walletData = await _createWalletOnline(network);
      } catch (e) {
        print("Electrum connection failed, creating wallet offline: $e");
        walletData = await createBitcoinWalletOffline(network);
      }
    } else {
      walletData = await createBitcoinWalletOffline(network);
    }

    return walletData;
  }

  /// --- ONLINE WALLET CREATION ---
  Future<Map<String, dynamic>> _createWalletOnline(Network network) async {
    final blockchain = await initBlockchain(network);
    final isTestnet = network != Network.Bitcoin;

    final mnemonics = await Mnemonic.create(WordCount.Words12);
    final mnemonicString = mnemonics.asString();

    final rootKey = await DescriptorSecretKey.create(network: network, mnemonic: mnemonics);
    final spendPath = await DerivationPath.create(
      path: isTestnet ? "m/86'/1'/0'/0/0" : "m/86'/0'/0'/0/0",
    );
    final spendKey = await rootKey.derive(spendPath);

    final externalDescriptor = await Descriptor.newBip84(
      secretKey: spendKey,
      network: network,
      keychain: KeychainKind.External,
    );
    final internalDescriptor = await Descriptor.newBip84(
      secretKey: spendKey,
      network: network,
      keychain: KeychainKind.Internal,
    );

    final wallet = await Wallet.create(
      descriptor: externalDescriptor,
      changeDescriptor: internalDescriptor,
      network: network,
      databaseConfig: DatabaseConfig.memory(),
    );

    try {
      print('Starting initial wallet sync...');
      await wallet.sync(blockchain);
      print('Initial sync complete.');
    } catch (e) {
      print('Initial sync failed (can be synced later): $e');
    }

    final balance = await wallet.getBalance();
    final address = await wallet.getAddress(addressIndex: AddressIndex.lastUnused());
    final txHistory = await wallet.listTransactions(true);

    final walletData = {
      'mnemonic': mnemonicString,
      'network': isTestnet ? 'testnet' : 'mainnet',
      'external_descriptor': await externalDescriptor.asString(),
      'internal_descriptor': await internalDescriptor.asString(),
      'balance_sats': balance.confirmed,
      'bitcoin_address': address.address,
      'transaction_history': txHistory,
    };

    print('Wallet Created Successfully:\n${const JsonEncoder.withIndent('  ').convert(walletData)}');
    return walletData;
  }
  Future<Map<String, dynamic>> createBitcoinWalletOffline(Network network) async {
    final isTestnet = network != Network.Bitcoin;
    final mnemonics = await Mnemonic.create(WordCount.Words12);
    final mnemonicString = mnemonics.asString();

    final rootKey = await DescriptorSecretKey.create(network: network, mnemonic: mnemonics);
    final spendPath = await DerivationPath.create(
      path: isTestnet ? "m/86'/1'/0'/0/0" : "m/86'/0'/0'/0/0",
    );
    final spendKey = await rootKey.derive(spendPath);

    final externalDescriptor = await Descriptor.newBip84(
      secretKey: spendKey,
      network: network,
      keychain: KeychainKind.External,
    );
    final internalDescriptor = await Descriptor.newBip84(
      secretKey: spendKey,
      network: network,
      keychain: KeychainKind.Internal,
    );
    

    final walletData = {
      'mnemonic': mnemonicString,
      'network': isTestnet ? 'testnet' : 'mainnet',
      'external_descriptor': await externalDescriptor.asString(),
      'internal_descriptor': await internalDescriptor.asString(),
     
    };

    print('Offline wallet created:\n${const JsonEncoder.withIndent('  ').convert(walletData)}');
    return walletData;
  }

  Future<Map<String, dynamic>> restoreBitcoinWalletOffline({
    required Network network,
    required String mnemonic,
  }) async {
    final isTestnet = network != Network.Bitcoin;
    final mnemonicObj = await Mnemonic.fromString(mnemonic);

    final descriptorSecretKey = await DescriptorSecretKey.create(network: network, mnemonic: mnemonicObj);
    final externalDescriptor = await Descriptor.newBip84(
      secretKey: descriptorSecretKey,
      network: network,
      keychain: KeychainKind.External,
    );
    final internalDescriptor = await Descriptor.newBip84(
      secretKey: descriptorSecretKey,
      network: network,
      keychain: KeychainKind.Internal,
    );

    final walletData = {
      'mnemonic': mnemonic,
      'network': isTestnet ? 'testnet' : 'mainnet',
      'external_descriptor': await externalDescriptor.asString(),
      'internal_descriptor': await internalDescriptor.asString(),
    };

    print('Offline wallet restored:\n${const JsonEncoder.withIndent('  ').convert(walletData)}');
    return walletData;
  }

  /// --- RESTORE WALLET (ONLINE SYNC) ---
  Future<Map<String, dynamic>> restoreBitcoinWallet({
    required Network network,
    required String mnemonic,
  }) async {
    try {
      final blockchain = await initBlockchain(network);
      final isTestnet = network != Network.Bitcoin;

      final mnemonicObj = await Mnemonic.fromString(mnemonic);

      final descriptorSecretKey = await DescriptorSecretKey.create(
        network: network,
        mnemonic: mnemonicObj,
      );

      final externalDescriptor = await Descriptor.newBip84(
        secretKey: descriptorSecretKey,
        network: network,
        keychain: KeychainKind.External,
      );

      final internalDescriptor = await Descriptor.newBip84(
        secretKey: descriptorSecretKey,
        network: network,
        keychain: KeychainKind.Internal,
      );

      final wallet = await Wallet.create(
        descriptor: externalDescriptor,
        changeDescriptor: internalDescriptor,
        network: network,
        databaseConfig: DatabaseConfig.memory(),
      );

      try {
        await wallet.sync(blockchain);
      } catch (e) {
        print('Sync failed (wallet restored offline): $e');
      }

      final balance = await wallet.getBalance();
      final addressInfo = await wallet.getAddress(addressIndex: AddressIndex.lastUnused());
      final txHistory = await wallet.listTransactions(true);

      final walletData = {
        'mnemonic': mnemonic,
        'network': isTestnet ? 'testnet' : 'mainnet',
        'external_descriptor': await externalDescriptor.asString(),
        'internal_descriptor': await internalDescriptor.asString(),
        'balance_sats': balance.confirmed,
        'bitcoin_address': addressInfo.address,
        'transaction_history': txHistory,
      };

      print(
        'Wallet restored successfully:\n${const JsonEncoder.withIndent('  ').convert(walletData)}',
      );

      return walletData;
    } catch (e) {
      print('Error restoring wallet: $e');
      rethrow;
    }
  }

  // --- REST OF YOUR FUNCTIONS REMAIN UNCHANGED ---
  Future<List<ScannedOutput>> scanIncomingTransactions({
    required String scanPrivkeyHex,
    required String spendPubkeyHex,
    required List<String> txHexes,
  }) async {
    try {
      final SPScanResult res = await _api.spScanTransactions(
        scanPrivkeyHex: scanPrivkeyHex,
        spendPubkeyHex: spendPubkeyHex,
        txHexes: txHexes,
      );
      if (!res.success) {
        print('Scan failed: ${res.error}');
        return [];
      }

      print('Found ${res.results?.length ?? 0} SP outputs in transactions.');
      return res.results ?? [];
    } catch (e) {
      print('Error scanning transactions: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> previewTransaction({
    required String userMnemonic,
    required String recipientAddress,
    required int amountInSats,
    Network network = Network.Testnet,
    double? feeRate,
  }) async {
    await initBlockchain(network);

    if (amountInSats < 546) {
      throw Exception("Amount below dust limit (546 sats).");
    }

    try {
      final address = await Address.create(address: recipientAddress);
    } catch (e) {
      throw Exception("Invalid Bitcoin address.");
    }

    final mnemonic = await Mnemonic.fromString(userMnemonic);
    final secretKey = await DescriptorSecretKey.create(
      network: network,
      mnemonic: mnemonic,
    );

    final externalDescriptor = await Descriptor.newBip84(
      secretKey: secretKey,
      network: network,
      keychain: KeychainKind.External,
    );
    final internalDescriptor = await Descriptor.newBip84(
      secretKey: secretKey,
      network: network,
      keychain: KeychainKind.Internal,
    );

    final wallet = await Wallet.create(
      descriptor: externalDescriptor,
      changeDescriptor: internalDescriptor,
      network: network,
      databaseConfig: DatabaseConfig.memory(),
    );

    await wallet.sync(_electrumBlockchain!);

    final utxos = await wallet.listUnspent();
    if (utxos.isEmpty) {
      throw Exception('Wallet has no spendable UTXOs.');
    }

    final balance = await wallet.getBalance();
    if (balance.total < amountInSats) {
      throw Exception(
        "Insufficient funds: Available ${balance.total}, required $amountInSats",
      );
    }

    final address = await Address.create(address: recipientAddress);
    final script = await address.scriptPubKey();
    final finalFeeRate = feeRate ?? await _fetchRecommendedFeeRate();

    final txBuilder = TxBuilder()
      ..addRecipient(script, amountInSats)
      ..feeRate(finalFeeRate);

    final txBuilderResult = await txBuilder.finish(wallet);
    final psbt = txBuilderResult.psbt;
    final feeAmount = await psbt.feeAmount();

    return {
      'psbt': psbt,
      'wallet': wallet,
      'blockchain': _electrumBlockchain,
      'fee': feeAmount?.toInt() ?? 0,
      'amount': amountInSats,
      'recipientAddress': recipientAddress,
    };
  }

  Future<Map<String, dynamic>> confirmTransaction({
    required PartiallySignedTransaction psbt,
    required Wallet wallet,
    required Blockchain blockchain,
  }) async {
    final signedPsbt = await wallet.sign(psbt: psbt);
    final signedTx = await signedPsbt.extractTx();
    final txid = await signedTx.txid();
    final feeAmount = await signedPsbt.feeAmount();

    await blockchain.broadcast(signedTx);

    return {'txid': txid, 'bitcoin_transaction_fee': feeAmount?.toInt() ?? 0};
  }

  Future<double> _fetchRecommendedFeeRate({int targetBlocks = 15}) async {
    try {
      final feeRate = await _electrumBlockchain!.estimateFee(targetBlocks);
      final rate = feeRate.asSatPerVb();
      if (rate > 0) return rate;
    } catch (e) {
      print(" Failed to fetch fee rate: $e");
    }
    return 2.0;
  }
}
