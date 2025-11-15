part of 'loadbitcoin_wallet_bloc.dart';

@immutable
sealed class LoadbitcoinWalletEvent {}

final class LoadbitcoinWallletEvent extends LoadbitcoinWalletEvent {
  final String passcode;
  final String address;

  LoadbitcoinWallletEvent({required this.passcode, required this.address});
}

final class SetWalletPasscodeEvent extends LoadbitcoinWalletEvent {
  final String walletAddress;
  final String passcode;

  SetWalletPasscodeEvent({required this.walletAddress, required this.passcode});
}
