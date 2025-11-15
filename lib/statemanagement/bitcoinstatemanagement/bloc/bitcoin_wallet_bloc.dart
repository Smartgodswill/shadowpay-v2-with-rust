import 'dart:async';
import 'dart:convert';

import 'package:bdk_flutter/bdk_flutter.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ratel_wallet/bridge_definition.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/walletmodels.dart';
import 'package:ratel_wallet/wallets_services/walletservice.dart';

part 'bitcoin_wallet_event.dart';
part 'bitcoin_wallet_state.dart';

class BitcoinWalletBloc extends Bloc<BitcoinWalletEvent, BitcoinWalletState> {
  final Ratelwallet api;
  final _secureStorage = const FlutterSecureStorage();
  BitcoinWalletBloc(this.api) : super(BitcoinWalletInitial()) {
    on<BitcoinWalletEvent>((event, emit) {});
    on<CreatebitcoinWalletEvent>(_createBitcoinWallet);
    on<RestorebitcoinWalletEvent>(_restoreBitcoinWallet);
  }

  FutureOr<void> _createBitcoinWallet(
    CreatebitcoinWalletEvent event,
    Emitter<BitcoinWalletState> emit,
  ) async {
    emit(CreateBitcoinLoadingState());
    try {
      final Network network = Network.Testnet;
      final walletData = await SpWallet(api).createBitcoinWallet(network);
      print(walletData);
      final transactionHistory =
          (walletData['transaction_history'] as List<TransactionDetails>)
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
        mnemonic: walletData['mnemonic'],
        address: walletData['bitcoin_address'],
        externalDescriptor: walletData['external_descriptor'],
        internalDescriptor: walletData['internal_descriptor'],
        transactionsHistory: transactionHistory,
        balance: walletData['balance_sats'].toString(),
        network: walletData['network'],
       // sp_address: walletData['sp_address'],
        //sp_scan_pubkey: walletData['sp_scan_pubkey'],
        //sp_spend_pubkey: walletData['sp_spend_pubkey'],
        type: WalletType.bitcoin,
        walletn_name: event.walletName
        
      );
      debugPrint('wallet data $userData');

      final encryptedMnemonic = await encryptData(walletData['mnemonic'] ?? '');
      await _secureStorage.write(
        key: 'userBitcoinwallet',
        value: jsonEncode({
          'bitcoin_mnemonic': encryptedMnemonic,
          'bitcoin_address': walletData['bitcoin_address'],
          'balance_sats': walletData['balance_sats'],
          //'sp_address': walletData['sp_address'],
          'network': walletData['network'],
          'transaction_history': transactionHistory,
          'passcode': null,
          //"sp_scan_pubkey": walletData['sp_scan_pubkey'],
        //  "sp_spend_pubkey": walletData['sp_spend_pubkey'],
          "wallet_name": event.walletName
        }),
      );
      emit(CreateBitcoinsuccessState(userData));
    } catch (e) {
      emit(CreateBitcoinErrorState(message: "$e "));
    }
  }

  FutureOr<void> _restoreBitcoinWallet(
    RestorebitcoinWalletEvent event,
    Emitter<BitcoinWalletState> emit,
  ) async {
    emit(CreateBitcoinLoadingState());
    try {
      final network = Network.Testnet;
      final walletData = await SpWallet(
        api,
      ).restoreBitcoinWallet(network: network, mnemonic: event.mnemonics);
    final transaction_history =
          (walletData['transaction_history'] as List<TransactionDetails>)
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
        mnemonic: event.mnemonics,
        address: walletData['bitcoin_address'],
        externalDescriptor: walletData['external_descriptor'],
        internalDescriptor: walletData['internal_descriptor'],
        transactionsHistory: transaction_history,
        balance: int.tryParse(walletData['balance_sats']).toString(),
        network: walletData['network'],
        type: WalletType.bitcoin,
      );
      emit(CreateBitcoinsuccessState(userData));
    } catch (e) {
      emit(CreateBitcoinErrorState(message: "$e"));
    }
  }
}
