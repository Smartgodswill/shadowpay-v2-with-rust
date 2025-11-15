import 'dart:convert';
import 'package:bdk_flutter/bdk_flutter.dart';
import '../bridge_definition.dart';

class SpWallet {
  late final Ratelwallet _api;
  static Blockchain? _electrumBlockchain;
  SpWallet(this._api);

  Future<Blockchain> initBlockchain(
    Network network, {
    int maxRetries = 5,
  }) async {
    if (_electrumBlockchain != null) return _electrumBlockchain!;
  final servers = network == Network.Bitcoin
    ? [
        'ssl://electrum.blockstream.info:50002',
        'ssl://electrum.emzy.de:50002',
      ]
    : [
        'ssl://electrum.blockstream.info:60002',
        'ssl://tn.not.fyi:55002',
      ];

    Exception? lastError;
    for (int retry = 0; retry < maxRetries; retry++) {
      for (final server in servers) {
        try {
          print('Trying Electrum: $server (attempt ${retry + 1})');
          final bc = await Blockchain.create(
            config: BlockchainConfig.electrum(
              config: ElectrumConfig(
                url: server,
                socks5: null,
                retry: 2,
                timeout: 3,
                stopGap: 1,
                validateDomain: false,
              ),
            ),
          );
          _electrumBlockchain = bc;
          print('Connected to Electrum: $server');
          return bc;
        } catch (e) {
          print('Electrum failed for $server: $e');
          lastError = Exception('Electrum $server: $e');
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }
    
    }
    throw Exception(
      'Electrum connection failed after $maxRetries retries. Last: ${lastError?.toString() ?? "Unknown"}. '
      'Check network; try mainnet or offline mode for new wallets.',
    );
  }

  Future<Map<String, dynamic>> createBitcoinWallet(Network network) async {
    final blockchain = await initBlockchain(network);
    final isTestnet = network != Network.Bitcoin;

    final mnemonics = await Mnemonic.create(WordCount.Words12);
    final mnemonicString = mnemonics.asString();

    final rootKey = await DescriptorSecretKey.create(
      network: network,
      mnemonic: mnemonics,
    );

    final spendPath = await DerivationPath.create(
      path: isTestnet ? "m/86'/1'/0'/0/0" : "m/86'/0'/0'/0/0",
    );
    final scanPath = await DerivationPath.create(
      path: isTestnet ? "m/86'/1'/0'/0/1" : "m/86'/0'/0'/0/1",
    );

    final spendKey = await rootKey.derive(spendPath);
    final scanKey = await rootKey.derive(scanPath);
    final spendXpub = await spendKey.asString();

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

   /*final spResult = await _api.spGenerateAddressFromMnemonic(
      mnemonic: mnemonicString,
      spendPath: isTestnet ? "m/86'/1'/0'/0/0" : "m/86'/0'/0'/0/0",
      scanPath: isTestnet ? "m/86'/1'/0'/0/1" : "m/86'/0'/0'/0/1",
      passphrase: "",
      isTestnet: isTestnet,
    );*/

   /* if (!spResult.success || spResult.address == null) {
      throw Exception('SP address generation failed: ${spResult.error}');
    }
    final spAddress = spResult.address!;*/

    try {
      print('Starting initial wallet sync...');
      await wallet.sync(blockchain);
      print('Initial sync complete.');
    } catch (e) {
      print('Initial sync failed (will retry later): $e');
    }

    final balance = await wallet.getBalance();
    final address = await wallet.getAddress(
      addressIndex: AddressIndex.lastUnused(),
    );
    final txHistory = await wallet.listTransactions(true);

    final walletData = {
      'mnemonic': mnemonicString,
      'network': isTestnet ? 'testnet' : 'mainnet',
      'external_descriptor': await externalDescriptor.asString(),
      "internal_descriptor": await internalDescriptor.asString(),
      'balance_sats': balance.confirmed,
      'bitcoin_address': address.address,
      'transaction_history': txHistory,
     // 'sp_address': spAddress.address,
      //'sp_scan_pubkey': spAddress.scanPubkey,
      //'sp_spend_pubkey': spAddress.spendPubkey,
    };

    print(
      ' Wallet Created Successfully:\n${const JsonEncoder.withIndent('  ').convert(walletData)}',
    );

    return walletData;
  }

  Future<Map<String, dynamic>> restoreBitcoinWallet({
    required Network network,
    required String mnemonic,
  }) async {
    try {
      final blockchain = await initBlockchain(network);
      final isTestnet = network != Network.Bitcoin;

      // Reconstruct mnemonic
      final mnemonicObj = await Mnemonic.fromString(mnemonic);

      // Create root descriptor secret key
      final descriptorSecretKey = await DescriptorSecretKey.create(
        network: network,
        mnemonic: mnemonicObj,
      );

      // Derive external/internal descriptors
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

      // Create wallet
      final wallet = await Wallet.create(
        descriptor: externalDescriptor,
        changeDescriptor: internalDescriptor,
        network: network,
        databaseConfig: DatabaseConfig.memory(),
      );

      await wallet.sync(blockchain);
      final balance = await wallet.getBalance();
      final addressInfo = await wallet.getAddress(
        addressIndex: AddressIndex.lastUnused(),
      );
      final txHistory = await wallet.listTransactions(true);
      final spResult = await _api.spGenerateAddressFromMnemonic(
        mnemonic: mnemonic,
        spendPath: isTestnet ? "m/86'/1'/0'/0/0" : "m/86'/0'/0'/0/0",
        scanPath: isTestnet ? "m/86'/1'/0'/0/1" : "m/86'/0'/0'/0/1",
        passphrase: "",
        isTestnet: isTestnet,
      );

      if (!spResult.success || spResult.address == null) {
        throw Exception('SP address generation failed: ${spResult.error}');
      }

      final spAddress = spResult.address!;

      // Build wallet data
      final walletData = {
        'mnemonic': mnemonic,
        'network': isTestnet ? 'testnet' : 'mainnet',
        'external_descriptor': await externalDescriptor.asString(),
        'internal_descriptor': await internalDescriptor.asString(),
        'balance_sats': balance.confirmed,
        'bitcoin_address': addressInfo.address,
        'transaction_history': txHistory,
        'sp_address': spAddress.address,
        'sp_scan_pubkey': spAddress.scanPubkey,
        'sp_spend_pubkey': spAddress.spendPubkey,
      };

      print(
        'Wallet restored successfully:\n${const JsonEncoder.withIndent('  ').convert(walletData)}',
      );

      return walletData;
    } catch (e) {
      print('Error restoring wallet: $e');
      rethrow; // propagate the error
    }
  }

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

 
  // --- SILENT PAYMENT TRANSACTION FUNCTION ---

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
      if (rate > 0) {
        return rate;
      }
    } catch (e) {
      print(" Failed to fetch fee rate: $e");
    }
    return 2.0;
  }
}
