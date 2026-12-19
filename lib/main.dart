import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'core/repo.dart';
import 'core/theme.dart';
import 'screens/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await Repo.i.load();
  runApp(const VerdeCamApp());
}

class VerdeCamApp extends StatelessWidget {
  const VerdeCamApp({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Repo.i,
        builder: (_, __) => MaterialApp(
          title: 'VerdeCam',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: Repo.i.mode,
          home: const Shell(),
        ),
      );
}
