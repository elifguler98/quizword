import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);

    Widget bigAction({
      required String title,
      required String subtitle,
      required IconData icon,
      required VoidCallback onTap,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          height: 108,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: t.colorScheme.primary.withOpacity(.10),
                    ),
                    child: Icon(
                      icon,
                      color: t.colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: t.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(subtitle, style: t.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight + 1),
        child: AppBar(
          title: RichText(
            text: TextSpan(
              style: t.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
              children: [
                const TextSpan(text: 'Quiz'),
                TextSpan(
                  text: 'Word',
                  style: TextStyle(color: t.colorScheme.primary),
                ),
              ],
            ),
          ),
          centerTitle: true,


          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(
              height: 1,
              color: t.colorScheme.outline.withOpacity(0.25),
            ),
          ),
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                bigAction(
                  title: 'Quiz Yap',
                  subtitle: 'Kelime bilgini test et, seri yakala.',
                  icon: Icons.quiz_rounded,
                  onTap: () => context.push(AppRoutes.quiz),
                ),
                const SizedBox(height: 14),
                bigAction(
                  title: 'Kelime Ekle',
                  subtitle: 'Kendi sözlüğünü oluştur ve yönet.',
                  icon: Icons.library_add_rounded,
                  onTap: () => context.push(AppRoutes.words),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

