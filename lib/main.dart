import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'theme.dart';
import 'verse.dart';
import 'verse_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(VerseApp(verses: await loadVerses()));
}

class VerseApp extends StatefulWidget {
  const VerseApp({super.key, required this.verses});

  final List<Verse> verses;

  @override
  State<VerseApp> createState() => _VerseAppState();
}

class _VerseAppState extends State<VerseApp> {
  // Ainda não é salvo: a persistência entra junto com as Configurações.
  ThemeMode _mode = ThemeMode.system;

  void _cycleTheme() => setState(() {
        _mode = ThemeMode.values[(_mode.index + 1) % ThemeMode.values.length];
      });

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Versículo do Dia',
        debugShowCheckedModeBanner: false,
        theme: appTheme(Brightness.light),
        darkTheme: appTheme(Brightness.dark),
        themeMode: _mode,
        themeAnimationDuration: const Duration(milliseconds: 300),
        home: HomeScreen(
          verses: widget.verses,
          themeMode: _mode,
          onCycleTheme: _cycleTheme,
        ),
      );
}
