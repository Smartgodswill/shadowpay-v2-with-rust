part of 'bitcoin_wallet_bloc.dart';

@immutable
sealed class BitcoinWalletState {}

final class BitcoinWalletInitial extends BitcoinWalletState {}

final class CreateBitcoinLoadingState extends BitcoinWalletState {}

final class CreateBitcoinsuccessState extends BitcoinWalletState {
  final WalletData walletData;
  CreateBitcoinsuccessState(this.walletData);
}

final class CreateBitcoinErrorState extends BitcoinWalletState {
  final String message;
  CreateBitcoinErrorState({required this.message});
}
