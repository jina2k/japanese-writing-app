part of 'character_boxes_bloc.dart';

class CharacterBoxesState {
  final List<String> boxes;

  CharacterBoxesState({required this.boxes});

  CharacterBoxesState copyWith({List<String>? strings}) {
    return CharacterBoxesState(boxes: strings ?? boxes);
  }
}
