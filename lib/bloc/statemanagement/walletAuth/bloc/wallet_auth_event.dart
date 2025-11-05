part of 'wallet_auth_bloc.dart';

@immutable
sealed class WalletAuthEvent {}





class LoadBitcoinWalletEvent extends WalletAuthEvent {}

final class SetWalletPasscodeEvent extends WalletAuthEvent {
  final String walletAddress;
  final String passcode;

  SetWalletPasscodeEvent({required this.walletAddress, required this.passcode});
}

final class GetWalletByAddressEvent extends WalletAuthEvent {
  final String walletAddress;
  GetWalletByAddressEvent( {required this.walletAddress});
}

class EnableBiometricEvent extends WalletAuthEvent {
  final String walletAddress;
  EnableBiometricEvent(this.walletAddress);
}

final class VerifyWalletPasscodeEvent extends WalletAuthEvent {
  final String walletAddress;
  final String inputPasscode;

  VerifyWalletPasscodeEvent({
    required this.walletAddress,
    required this.inputPasscode,
  });
}

final class TryBiometricLoginEvent extends WalletAuthEvent {
  final String walletAddress;

  TryBiometricLoginEvent({required this.walletAddress});
}


