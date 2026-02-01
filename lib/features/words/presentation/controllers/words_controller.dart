import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/words_repository_impl.dart';
import '../../domain/entities/word.dart';
import '../../domain/repositories/words_repository.dart';

final _dbProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final wordsRepositoryProvider = Provider<WordsRepository>((ref) {
  return WordsRepositoryImpl(ref.watch(_dbProvider));
});

final wordsStreamProvider = StreamProvider<List<Word>>((ref) {
  return ref.watch(wordsRepositoryProvider).watchWords();
});

final wordsControllerProvider = Provider<WordsController>((ref) {
  return WordsController(ref.watch(wordsRepositoryProvider));
});

class WordsController {
  WordsController(this._repo);
  final WordsRepository _repo;

  Future<void> add({required String en, required String tr, required String note}) async {
    final id = const Uuid().v4();
    await _repo.addWord(Word(id: id, en: en, tr: tr, note: note));
  }

  Future<void> update({required String id, required String en, required String tr, required String note}) async {
    await _repo.updateWord(Word(id: id, en: en, tr: tr, note: note));
  }

  Future<void> delete(String id) => _repo.deleteWord(id);
}
