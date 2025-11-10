import 'dart:async';
import 'dart:convert';
import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meta/meta.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/rust_bridgecreationwallet.dart';

// 👇 ADD THESE TWO LINES so your parts work properly
part 'createbitcoinwalllet_event.dart';
part 'createbitcoinwalllet_state.dart';

class CreatebitcoinwallletBloc
    extends Bloc<CreatebitcoinwallletEvent, CreatebitcoinwallletState> {
  final SpWallet spWallet;
  final String selectedLang;
  final _secureStorage = const FlutterSecureStorage();
  CreatebitcoinwallletBloc(this.spWallet, this.selectedLang)
    : super(CreatebitcoinwallletInitial()) {
    on<CreateBitcoinWalletEvent>(_onCreateBitcoinWallet);
    on<RestoreBitcoinWalletEvent>(_onRestoreBitcoinWallet);
    
  }
  



FutureOr<void> _onCreateBitcoinWallet(
  CreateBitcoinWalletEvent event,
  Emitter<CreatebitcoinwallletState> emit,
) async {
  emit(CreatebitcoinwallletLoadingState());
  try {
    final mneonics = await Mnemonic.create(WordCount.Words12);
    final Network network = Network.Testnet;

    final walletData = await spWallet.createBitcoinWallet(
      network: network,
      mnemonic: mneonics.toString(),
      type: event.walletType,
    );
    print(walletData); // Good for debugging—consider removing in prod

    final userWallet = Usersdatamodels(
      walletData['mnemonic'], // Assume String
      walletData['bitcoin_address'], // Assume String
      walletData['xpub_spend'], // Assume String
      walletData['xpub_scan'], // Assume String
      List<Map<String, dynamic>>.from(walletData['transaction_history'] ?? []), // Safe cast with null fallback
      (walletData['balance_sats'] ?? 0).toString(), // Assume int, convert to String, null-safe
      (walletData['sp_address'] ?? '').toString(), // Assume dynamic, null-safe
      walletData['network'], // Assume String
      selectedLanguage: selectedLang, // Assume defined elsewhere
      type: event.walletType,
    );

    // FIXED: Await encryptData to resolve Future<String> to String
    final encryptedMnemonic = await encryptData(walletData['mnemonic']);

    // Now safe to encode—no Futures in the map
    await _secureStorage.write(
      key: 'userBitcoinwallet',
      value: jsonEncode({
        'bitcoin_mnemonic': encryptedMnemonic, // Now a plain String
        'bitcoin_address': walletData['bitcoin_address'],
        'balance_sats': walletData['balance_sats'], // Keep as-is if int; jsonEncode handles it
        'xpub_spend': walletData['xpub_spend'],
        'xpub_scan': walletData['xpub_scan'],
        'sp_address': walletData['sp_address'],
        'network': walletData['network'],
        'transaction_history': walletData['transaction_history'], // List<Map> is encodable
      }),
    );

    emit(CreatebitcoinwallletSuccessState(userWallet));
  } catch (e) {
    
    emit(CreatebitcoinwallletFailureState(e.toString()));
  }
}

  //restore my user bitcoin wallets
  FutureOr<void> _onRestoreBitcoinWallet(
  RestoreBitcoinWalletEvent event,
  Emitter<CreatebitcoinwallletState> emit,
) async {
  emit(CreatebitcoinwallletLoadingState());
  try {
    final walletData = await spWallet.restoreBitcoinWallet(
      network: event.network,
      mnemonic: event.mnemonic,
      passphrase: event.passphrase,
      walletType: WalletType.bitcoin, // FIXED: Typo? Assuming it's event.walletType
    );
    final userWallet = Usersdatamodels(
      walletData['mnemonic'] ?? '', // FIXED: Null-safe
      walletData['bitcoin_address'] ?? '',
      walletData['xpub_spend'] ?? '',
      walletData['xpub_scan'] ?? '',
      List<Map<String, dynamic>>.from(walletData['transaction_history'] ?? []),
      (walletData['balance_sats'] ?? 0).toString(),
      (walletData['sp_address'] ?? '').toString(),
      walletData['network'] ?? '',
      selectedLanguage: selectedLang,
      type: WalletType.bitcoin, // FIXED: Use constant if not from event
    );
    print(userWallet); // Consider debugPrint for levels

    // FIXED: Persist restored wallet (mirroring create logic)
    final encryptedMnemonic = await encryptData(walletData['mnemonic'] ?? '');
    await _secureStorage.write(
      key: 'userBitcoinwallet',
      value: jsonEncode({
        'bitcoin_mnemonic': encryptedMnemonic,
        'bitcoin_address': walletData['bitcoin_address'],
        'balance_sats': walletData['balance_sats'],
        'xpub_spend': walletData['xpub_spend'],
        'xpub_scan': walletData['xpub_scan'],
        'sp_address': walletData['sp_address'],
        'network': walletData['network'],
        'transaction_history': walletData['transaction_history'] ?? [],
        'passcode': null, // Explicit for new wallets
      }),
    );

    emit(CreatebitcoinwallletSuccessState(userWallet));
  } catch (e) {
    emit(CreatebitcoinwallletFailureState(e.toString()));
  }
}

  
}