part of 'createbitcoinwalllet_bloc.dart';  


@immutable
sealed class CreatebitcoinwallletState {}

final class CreatebitcoinwallletInitial extends CreatebitcoinwallletState {}

//creating Bitcoin wallet state
final class CreatebitcoinwallletLoadingState
    extends CreatebitcoinwallletState {}

final class CreatebitcoinwallletSuccessState extends CreatebitcoinwallletState {
  final Usersdatamodels walletData;
  CreatebitcoinwallletSuccessState(this.walletData);
}

final class CreatebitcoinwallletFailureState extends CreatebitcoinwallletState {
  final String message;
  CreatebitcoinwallletFailureState(this.message);
}