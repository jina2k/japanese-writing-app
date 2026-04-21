part of 'submit_counter_bloc.dart';

@immutable
abstract class SubmitCounterEvent {}

class UpdateSubmitCounterEvent extends SubmitCounterEvent {
  final int newCounter;

  UpdateSubmitCounterEvent({required this.newCounter});
}

class UpdateSuccessCounterEvent extends SubmitCounterEvent {
  final int newSuccess;

  UpdateSuccessCounterEvent({required this.newSuccess});
}
