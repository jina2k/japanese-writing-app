part of 'submit_counter_bloc.dart';

class SubmitCounterState {
  int successfulSubmit;
  int submitCounter;

  SubmitCounterState({required this.submitCounter, required this.successfulSubmit});

  SubmitCounterState copyWith({int? newCounter, int? newSuccess}) {
    return SubmitCounterState(
        submitCounter: newCounter ?? successfulSubmit, successfulSubmit: newSuccess ?? successfulSubmit);
  }
}
