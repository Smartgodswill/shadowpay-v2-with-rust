// ignore_for_file: non_constant_identifier_names

import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:ffi/ffi.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';

typedef SpGenerateSilentAddressNative =
    Pointer<Utf8> Function(
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Uint8,
    );

typedef SpGenerateSilentAddressDart =
    Pointer<Utf8> Function(
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      int,
    );

typedef SpScanForReceivedOutputsNative =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>);

typedef SpScanForReceivedOutputsDart =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>);

typedef SpCreateSilentOutputNative =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Uint8);

typedef SpCreateSilentOutputDart =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, int);

typedef SpConstructTransactionNative =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, Uint64, Uint8);

typedef SpConstructTransactionDart =
    Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>, int, int);

typedef SpSignPsbtNative =
    Pointer<Utf8> Function(
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
    );

typedef SpSignPsbtDart =
    Pointer<Utf8> Function(
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
      Pointer<Utf8>,
    );

typedef SpFreeStringNative = Void Function(Pointer<Utf8>);
typedef SpFreeStringDart = void Function(Pointer<Utf8>);

class SpWallet {
  late final DynamicLibrary _lib;
  late final SpGenerateSilentAddressDart _generateSilentAddress;
  late final SpScanForReceivedOutputsDart _spScanForReceivedOutputs;
  late final SpCreateSilentOutputDart _createSilentOutput;
  late final SpConstructTransactionDart _constructTransaction;
  late final SpSignPsbtDart _signPsbt;
  late final SpFreeStringDart _freeString;

  static Blockchain? _electrumBlockchain;

  SpWallet() {
    if (Platform.isAndroid) {
      _lib = DynamicLibrary.open('libsp_wallet.so');
    } else if (Platform.isIOS || Platform.isMacOS) {
      _lib = DynamicLibrary.open('libsp_wallet.dylib');
    } else if (Platform.isLinux) {
      _lib = DynamicLibrary.open('libsp_wallet.so');
    } else if (Platform.isWindows) {
      _lib = DynamicLibrary.open('sp_wallet.dll');
    } else {
      throw UnsupportedError('Unsupported platform');
    }

    _generateSilentAddress = _lib
        .lookupFunction<
          SpGenerateSilentAddressNative,
          SpGenerateSilentAddressDart
        >('sp_generate_silent_address_from_mnemonic');

    _spScanForReceivedOutputs = _lib
        .lookupFunction<
          SpScanForReceivedOutputsNative,
          SpScanForReceivedOutputsDart
        >('sp_scan_for_received_outputs');

    _createSilentOutput = _lib
        .lookupFunction<SpCreateSilentOutputNative, SpCreateSilentOutputDart>(
          'sp_create_silent_output_from_pubkeys',
        );

    _constructTransaction = _lib
        .lookupFunction<
          SpConstructTransactionNative,
          SpConstructTransactionDart
        >('sp_construct_transaction');

    _signPsbt = _lib.lookupFunction<SpSignPsbtNative, SpSignPsbtDart>(
      'sp_sign_psbt',
    );

    _freeString = _lib.lookupFunction<SpFreeStringNative, SpFreeStringDart>(
      'sp_free_string',
    );
  }

  // === GENERATE SILENT ADDRESS ===
  Map<String, dynamic> generateSilentAddress({
    required String mnemonic,
    String spendPath = "m/86'/0'/0'/0/0",
    String scanPath = "m/86'/0'/0'/0/1",
    String passphrase = "",
    bool isTestnet = false,
  }) {
    final words = mnemonic.trim().split(' ');
    if (![12, 18, 24].contains(words.length)) {
      throw Exception('Invalid mnemonic length');
    }

    final mnemonicPtr = mnemonic.toNativeUtf8();
    final spendPtr = spendPath.toNativeUtf8();
    final scanPtr = scanPath.toNativeUtf8();
    final passPtr = passphrase.toNativeUtf8();

    final resultPtr = _generateSilentAddress(
      mnemonicPtr,
      spendPtr,
      scanPtr,
      passPtr,
      isTestnet ? 1 : 0,
    );

    malloc
      ..free(mnemonicPtr)
      ..free(spendPtr)
      ..free(scanPtr)
      ..free(passPtr);

    if (resultPtr == nullptr) throw Exception('Failed to generate SP address');

    final resultString = resultPtr.toDartString();
    _freeString(resultPtr);

    final result = jsonDecode(resultString);
    if (result['error'] != null) throw Exception(result['error']);
    return result;
  }

  // === SCAN INCOMING OUTPUTS ===
  Future<String> sp_scan_for_received_outputs({
    required String scanPrivHex,
    required String spendPubHex,
    required String outputsJson,
  }) async {
    final scanPtr = scanPrivHex.toNativeUtf8();
    final spendPtr = spendPubHex.toNativeUtf8();
    final outputsPtr = outputsJson.toNativeUtf8();

    final resultPtr = _spScanForReceivedOutputs(scanPtr, spendPtr, outputsPtr);

    final result = resultPtr.toDartString();
    _freeString(resultPtr);
    malloc.free(scanPtr);
    malloc.free(spendPtr);
    malloc.free(outputsPtr);

    return result;
  }

  // === CREATE SILENT OUTPUT ===
  Future<Map<String, dynamic>> createSilentOutput({
    required String spendPubHex,
    required String scanPubHex,
    required bool isTestnet,
  }) async {
    final spendPtr = spendPubHex.toNativeUtf8();
    final scanPtr = scanPubHex.toNativeUtf8();

    final resultPtr = _createSilentOutput(spendPtr, scanPtr, isTestnet ? 1 : 0);
    final resultString = resultPtr.toDartString();
    _freeString(resultPtr);

    malloc.free(spendPtr);
    malloc.free(scanPtr);

    return jsonDecode(resultString);
  }

  // === CONSTRUCT TRANSACTION ===
  Future<Map<String, dynamic>> constructTransaction({
    required String inputsJson,
    required String outputsJson,
    required int feeSat,
    required bool isTestnet,
  }) async {
    final inputsPtr = inputsJson.toNativeUtf8();
    final outputsPtr = outputsJson.toNativeUtf8();

    final resultPtr = _constructTransaction(
      inputsPtr,
      outputsPtr,
      feeSat,
      isTestnet ? 1 : 0,
    );
    final resultString = resultPtr.toDartString();
    _freeString(resultPtr);

    malloc.free(inputsPtr);
    malloc.free(outputsPtr);

    return jsonDecode(resultString);
  }

  // === SIGN PSBT ===
  Future<Map<String, dynamic>> signPsbt({
    required String psbtBase64,
    required String spendPrivHex,
    required String ephemeralPrivHex,
    required String scanPubHex,
  }) async {
    final psbtPtr = psbtBase64.toNativeUtf8();
    final spendPtr = spendPrivHex.toNativeUtf8();
    final ephPtr = ephemeralPrivHex.toNativeUtf8();
    final scanPtr = scanPubHex.toNativeUtf8();

    final resultPtr = _signPsbt(psbtPtr, spendPtr, ephPtr, scanPtr);
    final resultString = resultPtr.toDartString();
    _freeString(resultPtr);

    malloc
      ..free(psbtPtr)
      ..free(spendPtr)
      ..free(ephPtr)
      ..free(scanPtr);

    return jsonDecode(resultString);
  }

  // === INIT BLOCKCHAIN WITH RETRY ===
  Future<void> initBlockchain(Network network, {int maxRetries = 3}) async {
    if (_electrumBlockchain != null) return;

    final servers = network == Network.Bitcoin
        ? [
            'ssl://electrum.blockstream.info:50002',
            'ssl://electrum.emzy.de:50002',
          ]
        : [
            'ssl://electrum.blockstream.info:60002',
            'ssl://tn-electrum.luke.dashjr.org:50002',
          ];

    for (int retry = 0; retry < maxRetries; retry++) {
      try {
        final electrumUrl = servers[retry % servers.length];
        _electrumBlockchain = await Blockchain.create(
          config: BlockchainConfig.electrum(
            config: ElectrumConfig(
              url: electrumUrl,
              retry: 3,
              timeout: 10,
              stopGap: 10,
              validateDomain: true,
            ),
          ),
        );
        return;
      } catch (_) {
        if (retry == maxRetries - 1) {
          _electrumBlockchain = null;
          return;
        }
        await Future.delayed(Duration(seconds: retry * 2));
      }
    }
  }

  // === CREATE BITCOIN WALLET ===
  Future<Map<String, dynamic>> createBitcoinWallet({
    required Network network,
    required String mnemonic, required WalletType type,
  }) async {
    await initBlockchain(network);

    final rootKey = await DescriptorSecretKey.create(
      network: network,
      mnemonic: await Mnemonic.fromString(mnemonic),
    );

    final spendPath = await DerivationPath.create(
      path: network == Network.Bitcoin? "m/86'/0'/0'/0/0" : "m/86'/1'/0'/0/0",
    );

    final scanPath = await DerivationPath.create(
      path: network == Network.Bitcoin? "m/86'/0'/0'/0/1" : "m/86'/1'/0'/0/1",
    );

    final spendKey = await rootKey.derive(spendPath);
    final scanKey = await rootKey.derive(scanPath);

    final spendXpub = await spendKey.asString();
    final scanXpub = await scanKey.asString();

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

    final balance = await wallet.getBalance();
    final address = await wallet.getAddress(
      addressIndex: AddressIndex.lastUnused(),
    );
    final txHistory = await wallet.listTransactions( true);

    final spResult = generateSilentAddress(
      mnemonic: mnemonic,
      spendPath: network == Network.Bitcoin
          ? "m/86'/0'/0'/0/0"
          : "m/86'/1'/0'/0/0",
      scanPath: network == Network.Bitcoin
          ? "m/86'/0'/0'/0/1"
          : "m/86'/1'/0'/0/1",
      isTestnet: network != Network.Bitcoin
    );

    final txList = txHistory
        .map(
          (tx) => {
            "txid": tx.txid,
            "received": tx.received,
            "sent": tx.sent,
            "fee": tx.fee,
            "confirmations": tx.confirmationTime,
          },
        )
        .toList();

    return {
      "network": network == Network.Bitcoin ? "mainnet" : "testnet",
      "mnemonic": mnemonic,
      "bitcoin_address": address.address,
      "balance_sats": balance.confirmed,
      "xpub_spend": spendXpub.toString(),
      "xpub_scan": scanXpub.toString(),
      "sp_address": spResult['sp_address'],
      "scan_priv": spResult['scan_priv'],
      "internal_pubkey": spResult['internal_pubkey'],
      "transaction_history": txList,
    };
  }

  // === RESTORE BITCOIN WALLET ===
  Future<Map<String, dynamic>> restoreBitcoinWallet({
    required Network network,
    required String mnemonic,
    String passphrase = "", required WalletType walletType,
  }) async {
    await initBlockchain(network);

    final wordCount = mnemonic.trim().split(' ').length;
    if (![12, 18, 24].contains(wordCount)) {
      throw Exception("Mnemonic must be 12, 18, or 24 words");
    }

    final rootKey = await DescriptorSecretKey.create(
      network: network,
      mnemonic: await Mnemonic.fromString(mnemonic),
    );

    final spendPath = await DerivationPath.create(
      path: network == Network.Bitcoin? "m/86'/0'/0'/0/0" : "m/86'/1'/0'/0/0",
    );

    final scanPath = await DerivationPath.create(
      path: network == Network.Bitcoin? "m/86'/0'/0'/0/1" : "m/86'/1'/0'/0/1",
    );

    final spendKey = await rootKey.derive(spendPath);
    final scanKey = await rootKey.derive(scanPath);

    final spendXpub = await spendKey.asString();
    final scanXpub = await scanKey.asString();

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

    final balance = await wallet.getBalance();
    final address = await wallet.getAddress(
      addressIndex: AddressIndex.lastUnused(),
    );
    final txHistory = await wallet.listTransactions( true);

    final spResult = generateSilentAddress(
      mnemonic: mnemonic,
      spendPath: network == Network.Bitcoin
          ? "m/86'/0'/0'/0/0"
          : "m/86'/1'/0'/0/0",
      scanPath: network == Network.Bitcoin
          ? "m/86'/0'/0'/0/1"
          : "m/86'/1'/0'/0/1",
      passphrase: passphrase,
      isTestnet: network != Network.Bitcoin
    );

    final txList = txHistory
        .map(
          (tx) => {
            "txid": tx.txid,
            "received": tx.received,
            "sent": tx.sent,
            "fee": tx.fee,
            "confirmations": tx.confirmationTime,
          },
        )
        .toList();

    return {
      "network": network == Network.Bitcoin ? "mainnet" : "testnet",
      "mnemonic": mnemonic,
      "bitcoin_address": address.address,
      "balance_sats": balance.confirmed,
      "xpub_spend": spendXpub.toString(),
      "xpub_scan": scanXpub.toString(),
      "sp_address": spResult['sp_address'],
      "scan_priv": spResult['scan_priv'],
      "internal_pubkey": spResult['internal_pubkey'],
      "transaction_history": txList,
    };
  }

  // === OTHER WALLETS (LIGHTNING, TRX, CNGN) ===
  Future<Map<String, dynamic>> createLightningWallet({
    required String mnemonic,
  }) async {
    return {
      "mnemonic": mnemonic,
      "wallet_address": null,
      "balance_sats": 0,
      "transaction_history": [],
    };
  }

  Future<Map<String, dynamic>> restoreLightningWallet({
    required String mnemonic,
  }) async {
    return createLightningWallet(mnemonic: mnemonic);
  }

  Future<Map<String, dynamic>> createTrxWallet({
    required String mnemonic,
  }) async {
    return {
      "mnemonic": mnemonic,
      "wallet_address": null,
      "balance_sats": 0,
      "transaction_history": [],
    };
  }

  Future<Map<String, dynamic>> restoreTrxWallet({
    required String mnemonic,
  }) async {
    return createTrxWallet(mnemonic: mnemonic);
  }

  Future<Map<String, dynamic>> createCngnWallet({
    required String mnemonic,
  }) async {
    return {
      "mnemonic": mnemonic,
      "wallet_address": null,
      "balance_sats": 0,
      "transaction_history": [],
    };
  }

  Future<Map<String, dynamic>> restoreCngnWallet({
    required String mnemonic,
  }) async {
    return createCngnWallet(mnemonic: mnemonic);
  }
}
