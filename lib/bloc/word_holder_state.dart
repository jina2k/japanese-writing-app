part of 'word_holder_bloc.dart';

class WordHolderState {
  int cachedWordIndex;
  bool multipleChoice;
  late List<int> listOfWordIndexes;

  WordHolderState({required this.cachedWordIndex, required this.multipleChoice, required this.listOfWordIndexes});

  WordHolderState copyWith({int? currentIndex, bool? currentChoice, List<int>? currentList}) {
    return WordHolderState(
      cachedWordIndex: currentIndex ?? cachedWordIndex,
      multipleChoice: currentChoice ?? multipleChoice,
      listOfWordIndexes: currentList ?? listOfWordIndexes,
    );
  }
}
