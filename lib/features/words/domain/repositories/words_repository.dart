import '../entities/word.dart';

abstract interface class WordsRepository {
  Stream<List<Word>> watchWords();
  Future<void> addWord(Word word);
  Future<void> updateWord(Word word);
  Future<void> deleteWord(String id);
}
