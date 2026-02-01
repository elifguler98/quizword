import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../words/presentation/controllers/words_controller.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final wordsAsync = ref.watch(wordsStreamProvider);

    Widget statCard({required String title, required String value, required IconData icon}) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: t.colorScheme.secondary.withOpacity(.18),
                ),
                child: Icon(icon, color: t.colorScheme.secondary),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(value, style: t.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('İstatistikler')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: wordsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (words) {

            final total = words.length;

            return Column(
              children: [
                statCard(title: 'Toplam Kelime', value: '$total', icon: Icons.book_rounded),
                statCard(title: 'Hedef', value: 'Günde 10', icon: Icons.flag_rounded),
                statCard(title: 'Odak', value: 'QuizWord', icon: Icons.auto_awesome_rounded),

              ],
            );
          },
        ),
      ),
    );
  }
}
