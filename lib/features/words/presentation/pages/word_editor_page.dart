import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/words_controller.dart';
import '../../domain/entities/word.dart';

class WordEditorPage extends ConsumerStatefulWidget {
  const WordEditorPage({super.key});

  @override
  ConsumerState<WordEditorPage> createState() => _WordEditorPageState();
}

class _WordEditorPageState extends ConsumerState<WordEditorPage> {
  final _en = TextEditingController();
  final _tr = TextEditingController();
  final _note = TextEditingController();

  Word? _editing;

  @override
  void dispose() {
    _en.dispose();
    _tr.dispose();
    _note.dispose();
    super.dispose();
  }

  void _fillForEdit(Word w) {
    setState(() {
      _editing = w;
      _en.text = w.en;
      _tr.text = w.tr;
      _note.text = w.note;
    });
  }

  void _reset() {
    setState(() {
      _editing = null;
      _en.clear();
      _tr.clear();
      _note.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final wordsAsync = ref.watch(wordsStreamProvider);
    final controller = ref.read(wordsControllerProvider);

    Future<void> submit() async {
      if (_en.text.trim().isEmpty || _tr.text.trim().isEmpty) return;

      if (_editing == null) {
        await controller.add(en: _en.text, tr: _tr.text, note: _note.text);
      } else {
        await controller.update(
          id: _editing!.id,
          en: _en.text,
          tr: _tr.text,
          note: _note.text,
        );
      }
      _reset();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Kelime Yönetimi')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          _editing == null ? 'Yeni Kelime' : 'Güncelle',
                          style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        if (_editing != null)
                          TextButton.icon(
                            onPressed: _reset,
                            icon: const Icon(Icons.close_rounded),
                            label: const Text('İptal'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _en,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'İngilizce',
                        hintText: 'Örn: abandon',
                        prefixIcon: Icon(Icons.language_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _tr,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Türkçe',
                        hintText: 'Örn: terk etmek',
                        prefixIcon: Icon(Icons.translate_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _note,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Açıklama / Örnek',
                        hintText: 'Kısa not veya örnek cümle…',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: submit,
                            icon: Icon(_editing == null ? Icons.add_rounded : Icons.save_rounded),
                            label: Text(_editing == null ? 'Ekle' : 'Kaydet'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (_editing != null)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await controller.delete(_editing!.id);
                                _reset();
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                              label: const Text('Sil'),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: wordsAsync.when(
                data: (words) {
                  if (words.isEmpty) {
                    return Center(
                      child: Text(
                        'Henüz kelime yok.\nİlk kelimeni ekle 👇',
                        textAlign: TextAlign.center,
                        style: t.textTheme.bodyLarge,
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: words.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final w = words[i];
                      return Card(
                        child: ListTile(
                          onTap: () => _fillForEdit(w),
                          title: Text(
                            '${w.en}  —  ${w.tr}',
                            style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          subtitle: (w.note.isEmpty)
                              ? null
                              : Text(w.note, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: const Icon(Icons.edit_rounded),
                        ),
                      );
                    },
                  );
                },
                error: (e, _) => Center(child: Text('Hata: $e')),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
