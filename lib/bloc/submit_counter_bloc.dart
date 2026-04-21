import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'submit_counter_event.dart';
part 'submit_counter_state.dart';

class SubmitCounterBloc extends Bloc<SubmitCounterEvent, SubmitCounterState> {
  SubmitCounterBloc(int newCounter, int newSuccess)
      : super(SubmitCounterState(submitCounter: newCounter, successfulSubmit: newSuccess)) {
    on<UpdateSubmitCounterEvent>((event, emit) {
      emit(state.copyWith(newCounter: event.newCounter));
    });

    on<UpdateSuccessCounterEvent>((event, emit) {
      emit(state.copyWith(newSuccess: event.newSuccess));
    });
  }
}
