import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'send_bitcoin_event.dart';
part 'send_bitcoin_state.dart';

class SendBitcoinBloc extends Bloc<SendBitcoinEvent, SendBitcoinState> {
  SendBitcoinBloc() : super(SendBitcoinInitial()) {
    on<SendBitcoinEvent>((event, emit) {
    });
  }
}
