part of 'character_boxes_bloc.dart';

@immutable
abstract class CharacterBoxesEvent {}

class ReInitiateBoxesEvent extends CharacterBoxesEvent {
  final int newSize;

  ReInitiateBoxesEvent({required this.newSize});
}

class PopulateStringEvent extends CharacterBoxesEvent {
  final String character;

  PopulateStringEvent({required this.character});
}

class PopulateLeftMostEmptyEvent extends CharacterBoxesEvent {
  final String answer;

  PopulateLeftMostEmptyEvent({required this.answer});
}

class RemoveLastStringEvent extends CharacterBoxesEvent {}
