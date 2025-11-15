part of 'loadbitcoin_wallet_bloc.dart';

@immutable
sealed class LoadbitcoinWalletState {}

final class LoadbitcoinWalletInitial extends LoadbitcoinWalletState {}

final class LoadbitcoinWalletLoadingState extends LoadbitcoinWalletState {}

final class LoadbitcoinWalletSuccessState extends LoadbitcoinWalletState {
  final WalletData walletData;
  LoadbitcoinWalletSuccessState({required this.walletData});
}


final class WalletAuthLoadedState extends LoadbitcoinWalletState{
  final WalletData wallet;
  WalletAuthLoadedState(this.wallet);
}
final class LoadbitcoinWalletErrorState extends LoadbitcoinWalletState {
  final String message;
  LoadbitcoinWalletErrorState({required this.message});
}
