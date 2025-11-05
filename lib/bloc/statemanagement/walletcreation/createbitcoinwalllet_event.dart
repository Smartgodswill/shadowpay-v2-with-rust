part of 'createbitcoinwalllet_bloc.dart';

@immutable
sealed class CreatebitcoinwallletEvent {}

class CreateBitcoinWalletEvent extends CreatebitcoinwallletEvent {
  final Network network;
  final String? walletName;
  final WalletType walletType;

  CreateBitcoinWalletEvent({
    required this.network,
    this.walletName,
    this.walletType = WalletType.bitcoin,
  });
}

class RestoreBitcoinWalletEvent extends CreatebitcoinwallletEvent{
  final Network network;
  final String mnemonic;
  final String passphrase;
  final String? walletName;
  final WalletType walletType;

  RestoreBitcoinWalletEvent({
    required this.network,
    required this.mnemonic,
    this.passphrase = "",
    this.walletName,
    this.walletType = WalletType.bitcoin,
  });
}

