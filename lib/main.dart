import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
    if (!apiKey.startsWith('YOUR_')) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else {
      debugPrint('Running in Demo Mode: Placeholders found in firebase_options.dart');
    }
  } catch (e) {
    debugPrint('Firebase initialization failed, falling back to offline Demo Mode: $e');
  }
  runApp(const ProviderScope(child: LinkerApp()));
}

class LinkerApp extends ConsumerWidget {
  const LinkerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Linker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
