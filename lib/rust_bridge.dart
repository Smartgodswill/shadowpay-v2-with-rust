import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:ffi/ffi.dart';

typedef SpGenerateSilentAddressNative = Pointer<Utf8> Function(
  Pointer<Utf8>, 
  Pointer<Utf8>, 
  Pointer<Utf8>,
  Pointer<Utf8>, 
  Uint8, 
);

typedef SpGenerateSilentAddressDart = Pointer<Utf8> Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  Pointer<Utf8>,
  int,
);

typedef SpFreeStringNative = Void Function(Pointer<Utf8>);
typedef SpFreeStringDart = void Function(Pointer<Utf8>);

class SpWallet {
  late final DynamicLibrary _lib;
  late final SpGenerateSilentAddressDart _generateSilentAddress;
  late final SpFreeStringDart _freeString;

  static Blockchain? _electrumBlockchain;

  SpWallet() {
    if (Platform.isAndroid) {
      _lib = DynamicLibrary.open('libsp_wallet.so');
    } else if (Platform.isMacOS) {
      _lib = DynamicLibrary.open('libsp_wallet.dylib');
    } else if (Platform.isLinux) {
      _lib = DynamicLibrary.open('libsp_wallet.so');
    } else if (Platform.isWindows) {
      _lib = DynamicLibrary.open('sp_wallet.dll');
    } else {
      throw UnsupportedError('Unsupported platform');
    }

    _generateSilentAddress = _lib.lookupFunction<
        SpGenerateSilentAddressNative,
        SpGenerateSilentAddressDart>('sp_generate_silent_address_from_mnemonic');

    _freeString =
        _lib.lookupFunction<SpFreeStringNative, SpFreeStringDart>('sp_free_string');
  }

  Map<String, dynamic> generateSilentAddress({
    required String mnemonic,
    String spendPath = "m/86'/0'/0'/0/0",
    String scanPath = "m/86'/0'/0'/0/1",
    String passphrase = "",
    bool isTestnet = false,
  }) {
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

    if (resultPtr == nullptr) {
      throw Exception('Failed to generate silent address');
    }

    final resultString = resultPtr.toDartString();
    _freeString(resultPtr);

    return jsonDecode(resultString);
  }

  Future<void> initBlockchain(Network network) async {
    if (_electrumBlockchain != null) return;

    final electrumUrl = network == Network.Bitcoin
    ? "ssl://electrum.blockstream.info:50002" // mainnet
    : "ssl://electrum.blockstream.info:60002"; // testnet



    _electrumBlockchain = await Blockchain.create(
      config: BlockchainConfig.electrum(
        config: ElectrumConfig(
          url: electrumUrl,
          retry: 5,
          timeout: 20,
          stopGap: 20,
          validateDomain: true,
        ),
      ),
    );
  }

 
  Future<Map<String, dynamic>> createWallet({
    required Network network,
    required String mnemonic, 
  }) async {
    await initBlockchain(network);

    final rootKey = await DescriptorSecretKey.create(
      network: network,
      mnemonic: await Mnemonic.fromString(mnemonic),
    );

    final spendPath = await DerivationPath.create(
      path: network == Network.Bitcoin ? "m/86'/0'/0'/0/0" : "m/86'/1'/0'/0/0",
    );

    final scanPath = await DerivationPath.create(
      path: network == Network.Bitcoin ? "m/86'/0'/0'/0/1" : "m/86'/1'/0'/0/1",
    );

    final spendKey = await rootKey.derive(spendPath);
    final scanKey = await rootKey.derive(scanPath);

    final spendXpub = await spendKey.asPublic();
    final scanXpub = await scanKey.asPublic();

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

    await wallet.sync(_electrumBlockchain!);

    final balance = await wallet.getBalance();
    final address = await wallet.getAddress(addressIndex: AddressIndex.lastUnused());
    final txHistory = await wallet.listTransactions(true);

    final spResult = generateSilentAddress(
    mnemonic: mnemonic,
    spendPath: spendPath.toString(),
    scanPath: scanPath.toString(),
    isTestnet: network != Network.Bitcoin,
  );

    final txList = txHistory.map((tx) => ({
  "txid": tx.txid,
  "received": tx.received,
  "sent": tx.sent,
  "fee": tx.fee,
  "confirmations": tx.confirmationTime,
})).toList(); 

    return {
      "network": network == Network.Bitcoin ? "mainnet" : "testnet",
      "mnemonic": mnemonic, 
      "bitcoin_address": address.address,
      "balance_sats": balance.confirmed,
      "xpub_spend": spendXpub.toString(),
      "xpub_scan": scanXpub.toString(),
      "sp_address":spResult['sp_address'],
      "transaction_history": txList,
    };
  }
}
