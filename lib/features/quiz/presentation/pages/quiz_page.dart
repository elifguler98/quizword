import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../words/domain/entities/word.dart';
import '../../../words/presentation/controllers/words_controller.dart';

class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key});

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  final _rng = Random();
  static const _maxQuestions = 10;

  List<Word> _pool = [];
  int _index = 0;
  int _correct = 0;
  bool _finished = false;

  Word? _current;
  List<String> _options = [];
  int? _selectedIndex;


  void _start(List<Word> words) {
    if (words.length < 4) {
      setState(() {
        _pool = words;
        _finished = true;
        _current = null;
        _options = [];
        _selectedIndex = null;
      });
      return;
    }

    final pool = List<Word>.from(words)..shuffle(_rng);
    _setQuestion(pool, 0, 0);
  }

  void _setQuestion(List<Word> pool, int index, int correct) {
    final limit = min(pool.length, _maxQuestions);

    if (index >= limit) {
      setState(() {
        _pool = pool;
        _index = index;
        _correct = correct;
        _finished = true;
        _current = null;
        _options = [];
        _selectedIndex = null;
      });
      return;
    }

    final current = pool[index];
    final wrong = pool.where((w) => w.id != current.id).toList()..shuffle(_rng);

    final optionSet = <String>{current.tr};
    for (final w in wrong) {
      optionSet.add(w.tr);
      if (optionSet.length == 4) break;
    }

    final options = optionSet.toList()..shuffle(_rng);

    setState(() {
      _pool = pool;
      _index = index;
      _correct = correct;
      _finished = false;
      _current = current;
      _options = options;
      _selectedIndex = null;
    });
  }

  void _select(int i) {
    if (_selectedIndex != null || _current == null) return;

    final chosen = _options[i];
    final ok = chosen == _current!.tr;

    setState(() {
      _selectedIndex = i;
      if (ok) _correct += 1;
    });
  }

  void _next() {
    if (_finished) return;
    if (_selectedIndex == null) return;
    _setQuestion(_pool, _index + 1, _correct);
  }

  void _restart(List<Word> words) {
    setState(() {
      _pool = [];
      _index = 0;
      _correct = 0;
      _finished = false;
      _current = null;
      _options = [];
      _selectedIndex = null;
    });
    _start(words);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final wordsAsync = ref.watch(wordsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz')),
      body: wordsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (words) {

          if (_pool.isEmpty && !_finished) {
            Future.microtask(() => _start(words));
          }

          if (words.length < 4) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'Quiz için en az 4 kelime gerekli.\nÖnce kelime ekle.',
                  textAlign: TextAlign.center,
                  style: t.textTheme.titleMedium,
                ),
              ),
            );
          }

          if (_finished) {
            final total = min(words.length, 10);
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Bitti!',
                          style: t.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text('Skor: $_correct/$total',
                            style: t.textTheme.titleLarge),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => _restart(words),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Yeniden Başla'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          final current = _current;
          if (current == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final reveal = _selectedIndex != null;

          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Soru ${_index + 1}/10', style: t.textTheme.bodyMedium),
                    const Spacer(),
                    Text('Doğru: $_correct', style: t.textTheme.bodyMedium),
                  ],
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('İngilizce', style: t.textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Text(
                          current.en,
                          style: t.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (current.note.isNotEmpty)
                          Text(current.note, style: t.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: _options.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final option = _options[i];
                      final isCorrect = option == current.tr;

                      final btnChild = Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(option, textAlign: TextAlign.center),
                      );

                      if (!reveal) {
                        return SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => _select(i),
                            child: btnChild,
                          ),
                        );
                      }

                      if (isCorrect) {
                        return SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: null,
                            child: btnChild,
                          ),
                        );
                      }

                      return SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: null,
                          child: btnChild,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _selectedIndex == null ? null : _next,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Devam'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
