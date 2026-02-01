import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/word.dart';
import '../../domain/repositories/words_repository.dart';

class WordsRepositoryImpl implements WordsRepository {
  WordsRepositoryImpl(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('words');

  @override
  Stream<List<Word>> watchWords() {
    return _col.orderBy('createdAt', descending: true).snapshots().map((snap) {
      return snap.docs.map((d) {
        final data = d.data();
        return Word(
          id: data['id'] as String,
          en: data['en'] as String,
          tr: data['tr'] as String,
          note: (data['note'] as String?) ?? '',
        );
      }).toList();
    });
  }

  @override
  Future<void> addWord(Word word) async {
    await _col.doc(word.id).set({
      'id': word.id,
      'en': word.en.trim(),
      'tr': word.tr.trim(),
      'note': word.note.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateWord(Word word) async {
    await _col.doc(word.id).update({
      'en': word.en.trim(),
      'tr': word.tr.trim(),
      'note': word.note.trim(),
    });
  }

  @override
  Future<void> deleteWord(String id) async {
    await _col.doc(id).delete();
  }
}
