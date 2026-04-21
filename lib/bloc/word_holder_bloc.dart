import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'word_holder_event.dart';
part 'word_holder_state.dart';

class WordHolderBloc extends Bloc<WordHolderEvent, WordHolderState> {
  WordHolderBloc(int index, bool currentChoice, List<int> wordIndexList)
      : super(WordHolderState(cachedWordIndex: index, multipleChoice: currentChoice, listOfWordIndexes: wordIndexList)) {
    on<UpdateWordEvent>((event, emit) {
      emit(state.copyWith(currentIndex: event.newIndex));
    });

    on<UpdateMultipleChoiceEvent>((event, emit) {
      emit(state.copyWith(currentChoice: event.newChoice));
    });

    on<UpdateWordListEvent>((event, emit) {
      emit(state.copyWith(currentList: event.newWordIndexes));
    });
  }
}
