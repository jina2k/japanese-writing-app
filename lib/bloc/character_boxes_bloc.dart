import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'character_boxes_event.dart';
part 'character_boxes_state.dart';

class CharacterBoxesBloc extends Bloc<CharacterBoxesEvent, CharacterBoxesState> {
  CharacterBoxesBloc(int size) : super(CharacterBoxesState(boxes: List.filled(size, ''))) {
    on<ReInitiateBoxesEvent>((event, emit) {
      emit(state.copyWith(strings: List.filled(event.newSize, '')));
    });

    on<PopulateStringEvent>((event, emit) {
      final updatedStrings = List<String>.from(state.boxes);
      final emptyIndex = updatedStrings.indexOf(''); // Find the first empty string

      if (emptyIndex != -1) {
        // Check if there is an empty string
        updatedStrings[emptyIndex] = event.character;
        emit(state.copyWith(strings: updatedStrings));
      }
    });

    on<PopulateLeftMostEmptyEvent>((event, emit) {
      final updatedStrings = List<String>.from(state.boxes);
      final answer = event.answer;

      for (int i = 0; i < updatedStrings.length; i++) {
        if (updatedStrings[i].isEmpty) {
          updatedStrings[i] = answer[i];
          break; // Break after populating the first empty string
        }
      }

      emit(state.copyWith(strings: updatedStrings));
    });

    on<RemoveLastStringEvent>((event, emit) {
      final updatedStrings = List<String>.from(state.boxes);
      for (int i = updatedStrings.length - 1; i >= 0; i--) {
        if (updatedStrings[i].isNotEmpty) {
          updatedStrings[i] = '';
          break;
        }
      }
      emit(state.copyWith(strings: updatedStrings));
    });
  }
}
