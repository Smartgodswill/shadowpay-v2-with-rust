part of 'bitcoin_wallet_bloc.dart';

@immutable
sealed class BitcoinWalletEvent {}

class CreatebitcoinWalletEvent extends BitcoinWalletEvent {
  final Network network;
  final String? walletName;
  final WalletType walletType;
  CreatebitcoinWalletEvent(this.network, this.walletName, this.walletType);
}

class RestorebitcoinWalletEvent extends BitcoinWalletEvent {
  final Network network;
  final String? walletName;
  final String mnemonics;
  final WalletType walletType;

  RestorebitcoinWalletEvent(this.network, this.walletName, this.walletType,this.mnemonics);
}
