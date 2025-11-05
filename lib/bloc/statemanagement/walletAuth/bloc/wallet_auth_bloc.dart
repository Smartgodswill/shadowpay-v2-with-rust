import 'dart:async';
import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meta/meta.dart';
import 'package:ratel_wallet/customutils/utils.dart';
import 'package:ratel_wallet/models/userdatamodels.dart';
import 'package:ratel_wallet/providers/bitcoinwalletserviceprovider.dart';
import 'package:ratel_wallet/rust_bridgecreationwallet.dart';

part 'wallet_auth_event.dart';
part 'wallet_auth_state.dart';

class WalletAuthBloc extends Bloc<WalletAuthEvent, WalletAuthState> {
  final SpWallet spWallet;
  final String selectedLang;
  final _secureStorage = const FlutterSecureStorage();

  WalletAuthBloc(this.spWallet, this.selectedLang) : super(WalletAuthInitial()) {
    on<LoadBitcoinWalletEvent>(_loadBitcoinWallet);
    on<SetWalletPasscodeEvent>(_setWalletPasscodeEvent);
    on<GetWalletByAddressEvent>(_getWalletByAddress);
    on<EnableBiometricEvent>(_enableBiometrics);
    on<VerifyWalletPasscodeEvent>(_verifyWalletPasscode);
    on<TryBiometricLoginEvent>(_tryBiometricLoginEvent);
  }

  FutureOr<void> _loadBitcoinWallet(
    LoadBitcoinWalletEvent event,
    Emitter<WalletAuthState> emit,
  ) async {
    emit(WalletAuthLoadingState());

    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) {
        emit(WalletAuthFailureState("Wallet Not Found"));
        return;
      }
      final data = jsonDecode(jsonString);
      final mnemonic = await decryptData(data['bitcoin_mnemonic']);
      final userWallet = Usersdatamodels(
        mnemonic,
        data['bitcoin_address'],
        data['xpub_spend'],
        data['xpub_scan'],
        List<Map<String, dynamic>>.from(data['transaction_history']),
        data['balance_sats'].toString(),
        data['sp_address'].toString(),
        data['network'],
        selectedLanguage: selectedLang,
        type: WalletType.bitcoin,
        passcode: data['passcode'],  // FIXED: Pass encrypted passcode from storage
      );

      emit(WalletAuthLoadedState(userWallet));
      print("Loading wallet data is $userWallet");  // Now shows passcode non-null
    } catch (e) {
      emit(WalletAuthFailureState(e.toString()));
    }
  }

  FutureOr<void> _setWalletPasscodeEvent(
    SetWalletPasscodeEvent event,
    Emitter<WalletAuthState> emit,
  ) async {
    try {
      // fetch wallet from storage
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) throw "Wallet not found";

      final data = jsonDecode(jsonString);

      if (data['bitcoin_address'] != event.walletAddress)
        throw "Wallet not found";

      // FIXED: Await with space after = (resolves Future to String)
      data['passcode'] = await encryptData(event.passcode);

      await _secureStorage.write(
        key: 'userBitcoinwallet',
        value: jsonEncode(data),
      );

      // FIXED: Re-read for fresh data, pass passcode to model
      final updatedJson = await _secureStorage.read(key: 'userBitcoinwallet');
      final updatedData = jsonDecode(updatedJson!);
      final mnemonic = await decryptData(updatedData['bitcoin_mnemonic']);

      final userWallet = Usersdatamodels(
        mnemonic,
        updatedData['bitcoin_address'],
        updatedData['xpub_spend'],
        updatedData['xpub_scan'],
        List<Map<String, dynamic>>.from(updatedData['transaction_history']),
        updatedData['balance_sats'].toString(),
        updatedData['sp_address'].toString(),
        updatedData['network'],
        selectedLanguage: selectedLang,
        type: WalletType.bitcoin,
        passcode: updatedData['passcode'],  // FIXED: Pass encrypted passcode
      );

      emit(WalletAuthSuccessState(userWallet));
    } catch (e) {
      print('Passcode save error: $e');  // FIXED: Log for debug
      emit(WalletAuthFailureState(e.toString()));
    }
  }

  FutureOr<void> _getWalletByAddress(
    GetWalletByAddressEvent event,
    Emitter<WalletAuthState> emit,
  ) async {
    emit(WalletAuthLoadingState());
    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) throw "Wallet not found";

      final data = jsonDecode(jsonString);
      if (data['bitcoin_address'] != event.walletAddress)
        throw "Wallet not found";

      final mnemonic = await decryptData(data['bitcoin_mnemonic']);
      final userWallet = Usersdatamodels(
        mnemonic,
        data['bitcoin_address'],
        data['xpub_spend'],
        data['xpub_scan'],
        List<Map<String, dynamic>>.from(data['transaction_history']),
        data['balance_sats'].toString(),
        data['sp_address'].toString(),
        data['network'],
        selectedLanguage: selectedLang,
        type: WalletType.bitcoin,
        passcode: data['passcode'],  // FIXED: Pass encrypted passcode
      );

      emit(WalletAuthLoadedState(userWallet));
    } catch (e) {
      emit(WalletAuthFailureState(e.toString()));
    }
  }

  FutureOr<void> _enableBiometrics(
    EnableBiometricEvent event,
    Emitter<WalletAuthState> emit,
  ) async {
    emit(WalletAuthLoadingState());
    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) throw "Wallet not found";

      final data = jsonDecode(jsonString);
      if (data['bitcoin_address'] != event.walletAddress)
        throw "Wallet not found";

      // Set biometric enabled
      data['biometric_enabled'] = true;

      await _secureStorage.write(
        key: 'userBitcoinwallet',
        value: jsonEncode(data),
      );

      final mnemonic = await decryptData(data['bitcoin_mnemonic']);
      final userWallet = Usersdatamodels(
        mnemonic,
        data['bitcoin_address'],
        data['xpub_spend'],
        data['xpub_scan'],
        List<Map<String, dynamic>>.from(data['transaction_history']),
        data['balance_sats'].toString(),
        data['sp_address'].toString(),
        data['network'],
        selectedLanguage: selectedLang,
        type: WalletType.bitcoin,
        passcode: data['passcode'], 
      );
      print('login data $userWallet');
      emit(WalletAuthSuccessState(userWallet));
    } catch (e) {
      emit(WalletAuthFailureState(e.toString()));
    }
  }

  FutureOr<void> _verifyWalletPasscode(
    VerifyWalletPasscodeEvent event,
    Emitter<WalletAuthState> emit,
  ) async {
    emit(WalletAuthLoadingState());
    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) throw "Wallet not found";

      final data = jsonDecode(jsonString);
      if (data['bitcoin_address'] != event.walletAddress) throw "Wallet not found";

      final storedPasscode = await decryptData(data['passcode'] ?? '');
      if (storedPasscode == event.inputPasscode) {
        final mnemonic = await decryptData(data['bitcoin_mnemonic']);
        final userWallet = Usersdatamodels(
          mnemonic,
          data['bitcoin_address'],
          data['xpub_spend'],
          data['xpub_scan'],
          List<Map<String, dynamic>>.from(data['transaction_history']),
          data['balance_sats'].toString(),
          data['sp_address'].toString(),
          data['network'],
          selectedLanguage: selectedLang,
          type: WalletType.bitcoin,
          passcode: data['passcode'], 
        );
        emit(WalletAuthSuccessState(userWallet));
      } else {
        emit(WalletAuthFailureState("Incorrect passcode"));
      }
    } catch (e) {
      emit(WalletAuthFailureState(e.toString()));
    }
  }

  FutureOr<void> _tryBiometricLoginEvent(
    TryBiometricLoginEvent event,
    Emitter<WalletAuthState> emit,
  ) async {
    emit(WalletAuthLoadingState());
    try {
      final jsonString = await _secureStorage.read(key: 'userBitcoinwallet');
      if (jsonString == null) throw "Wallet not found";

      final data = jsonDecode(jsonString);
      if (data['bitcoin_address'] != event.walletAddress) throw "Wallet not found";

      final isBiometricEnabled = data['biometric_enabled'] ?? false;
      if (!isBiometricEnabled) throw "Biometric not enabled";

      final biometricService = BiometricService();
      final authenticated = await biometricService.authenticateUser();

      if (authenticated) {
        final mnemonic = await decryptData(data['bitcoin_mnemonic']);
        final userWallet = Usersdatamodels(
          mnemonic,
          data['bitcoin_address'],
          data['xpub_spend'],
          data['xpub_scan'],
          List<Map<String, dynamic>>.from(data['transaction_history']),
          data['balance_sats'].toString(),
          data['sp_address'].toString(),
          data['network'],
          selectedLanguage: selectedLang,
          type: WalletType.bitcoin,
          passcode: data['passcode'],  // FIXED: Pass encrypted passcode
        );
        emit(WalletAuthSuccessState(userWallet));
      } else {
        emit(WalletAuthFailureState("Biometric authentication failed"));
      }
    } catch (e) {
      emit(WalletAuthFailureState(e.toString()));
    }
  }
}