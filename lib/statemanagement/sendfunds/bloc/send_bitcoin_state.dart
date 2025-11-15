part of 'send_bitcoin_bloc.dart';

@immutable
sealed class SendBitcoinState {}

final class SendBitcoinInitial extends SendBitcoinState {}

final class SendBitcoinLoadingState extends SendBitcoinState {}

final class SendBitcoinSuccessState extends SendBitcoinState {
  
}

final class SendBitcoinFailureState extends SendBitcoinState {
  final String message;
  SendBitcoinFailureState({required this.message});
}
