part of 'wallet_auth_bloc.dart';

@immutable
sealed class WalletAuthState {}

final class WalletAuthInitial extends WalletAuthState {}

final class WalletAuthLoadingState extends WalletAuthState {}

final class WalletAuthSuccessState extends WalletAuthState {
  final Usersdatamodels wallet;
  WalletAuthSuccessState(this.wallet);
}

final class WalletAuthLoadedState extends WalletAuthState {
  final Usersdatamodels wallet;
  WalletAuthLoadedState(this.wallet);
}

final class WalletAuthFailureState extends WalletAuthState {
  final String message;
  WalletAuthFailureState(this.message);
}
