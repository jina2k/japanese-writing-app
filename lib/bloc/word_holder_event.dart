part of 'word_holder_bloc.dart';

@immutable
abstract class WordHolderEvent {}

class UpdateWordEvent extends WordHolderEvent {
  final int newIndex;

  UpdateWordEvent({required this.newIndex});
}

class UpdateMultipleChoiceEvent extends WordHolderEvent {
  final bool newChoice;

  UpdateMultipleChoiceEvent({required this.newChoice});
}

class UpdateWordListEvent extends WordHolderEvent {
  final List<int> newWordIndexes;

  UpdateWordListEvent({required this.newWordIndexes});
}
