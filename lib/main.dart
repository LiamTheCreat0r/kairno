import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'day/day_controller.dart';
import 'router.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: KairnoApp()));
}

class KairnoApp extends ConsumerWidget {
  const KairnoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(dayLoaderProvider)) {
      AsyncData() => MaterialApp.router(
        title: 'Kairno',
        debugShowCheckedModeBanner: false,
        theme: mountainTheme,
        routerConfig: ref.watch(routerProvider),
      ),
      AsyncError() => MaterialApp(
        title: 'Kairno',
        debugShowCheckedModeBanner: false,
        theme: mountainTheme,
        home: _CannotOpen(onRetry: () => ref.invalidate(databaseProvider)),
      ),
      // Quelques millisecondes, juste après l'écran de démarrage.
      _ => const ColoredBox(color: KairnoColors.ink),
    };
  }
}

class _CannotOpen extends StatelessWidget {
  const _CannotOpen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ton carnet ne s’ouvre pas',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              const Text(
                'Rien n’est effacé. Vérifie qu’il reste de la place sur ton '
                'téléphone, puis réessaie.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.4,
                  color: KairnoColors.soft,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
            ],
          ),
        ),
      ),
    ),
  );
}
