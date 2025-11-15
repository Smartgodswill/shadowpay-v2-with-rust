import 'dart:async';
import 'dart:convert';

import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meta/meta.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';

part 'loadbitcoin_wallet_event.dart';
part 'loadbitcoin_wallet_state.dart';

class LoadbitcoinWalletBloc
    extends Bloc<LoadbitcoinWalletEvent, LoadbitcoinWalletState> {
  LoadbitcoinWalletBloc() : super(LoadbitcoinWalletInitial()) {
    on<LoadbitcoinWalletEvent>(_loadbitcoinWallet);
    on<SetWalletPasscodeEvent>(_setWalletPasscodeEvent);
  }

  final _secureStorage = const FlutterSecureStorage();

  FutureOr<void> _loadbitcoinWallet(
    LoadbitcoinWalletEvent event,
    Emitter<LoadbitcoinWalletState> emit,
  ) async {
    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) {
        emit(LoadbitcoinWalletErrorState(message: "Wallet not found"));
        return;
      }
      final data = jsonDecode(jsonString);
      final mnemonic = await decryptData(data['bitcoin_mnemonic']);
      final transactionHistory =
          (data['transaction_history'] as List<TransactionDetails>)
              .map(
                (tx) => {
                  'txid': tx.txid,
                  'received': tx.received,
                  'sent': tx.sent,
                  'confirmations': tx.confirmationTime,
                },
              )
              .toList();
      final userData = WalletData(
        mnemonic: mnemonic,
        address: data['bitcoin_address'],
        externalDescriptor: data['external_descriptor'],
        internalDescriptor: data['internal_descriptor'],
        transactionsHistory: transactionHistory,
        balance: int.tryParse(data['balance_sats']).toString(),
        network: data['network'],
       // sp_address: data['sp_address'],
       // sp_scan_pubkey: data['sp_scan_pubkey'],
        //sp_spend_pubkey: data['sp_spend_pubkey'],
        type: WalletType.bitcoin,
        passcode: data['passcode'],
      );
      emit(LoadbitcoinWalletSuccessState(walletData: userData));
    } catch (e) {
      emit(LoadbitcoinWalletErrorState(message: "$e"));
    }
  }

  FutureOr<void> _setWalletPasscodeEvent(
  SetWalletPasscodeEvent event,
  Emitter<LoadbitcoinWalletState> emit,
) async {
  try {
    final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
    if (jsonString == null) throw "Wallet not found";

    final data = jsonDecode(jsonString);

    if (data['bitcoin_address'] != event.walletAddress) {
      throw "Wallet not found";
    }

    // Encrypt and save passcode
    data['passcode'] = await encryptData(event.passcode);
    await _secureStorage.write(
      key: 'userBitcoinwallet',
      value: jsonEncode(data),
    );

    // Read updated wallet
    final updatedJson = await _secureStorage.read(key: 'userBitcoinwallet');
    final updatedData = jsonDecode(updatedJson!);

    // Decrypt mnemonic
    final mnemonic = await decryptData(updatedData['bitcoin_mnemonic']);

    // Build transaction history safely
    final transactionHistory = (updatedData['transaction_history'] as List<dynamic>?)
            ?.map(
              (tx) => {
                'txid': tx['txid'] ?? '',
                'received': tx['received'] ?? 0,
                'sent': tx['sent'] ?? 0,
                'confirmations': tx['confirmations'] ?? 0,
              },
            )
            .toList() ??
        [];

    // Ensure passcode is never null
    final savedPasscode = updatedData['passcode'] ?? '';

    final userWallet = WalletData(
      mnemonic: mnemonic,
      address: updatedData['bitcoin_address'] ?? '',
      externalDescriptor: updatedData['external_descriptor'] ?? '',
      internalDescriptor: updatedData['internal_descriptor'] ?? '',
      transactionsHistory: transactionHistory,
      balance: int.tryParse(updatedData['balance_sats']?.toString() ?? '0').toString(),
      network: updatedData['network'] ?? '',
     // sp_address: updatedData['sp_address'] ?? '',
     // sp_scan_pubkey: updatedData['sp_scan_pubkey'] ?? '',
     // sp_spend_pubkey: updatedData['sp_spend_pubkey'] ?? '',
      type: WalletType.bitcoin,
      passcode: savedPasscode,
    );

    emit(LoadbitcoinWalletSuccessState(walletData: userWallet));
  } catch (e) {
    print('Passcode save error: $e');
    emit(LoadbitcoinWalletErrorState(message: "$e"));
  }
}

}
