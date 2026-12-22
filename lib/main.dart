import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    return MaterialApp.router(
      title: 'Kairno',
      debugShowCheckedModeBanner: false,
      theme: mountainTheme,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
