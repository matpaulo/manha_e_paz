import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';
import 'library.dart';
import 'settings_screen.dart';
import 'theme.dart';
import 'theme_store.dart';
import 'verse.dart';
import 'verse_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PrefsThemeStore();
  runApp(VerseApp(
    verses: await loadVerses(),
    themeStore: store,
    library: await Library.load(PrefsListStore()),
    initialTheme: await store.load(),
  ));
}

class VerseApp extends StatefulWidget {
  const VerseApp({
    super.key,
    required this.verses,
    required this.themeStore,
    required this.library,
    this.initialTheme = ThemeMode.system,
  });

  final List<Verse> verses;
  final ThemeStore themeStore;
  final Library library;
  final ThemeMode initialTheme;

  @override
  State<VerseApp> createState() => _VerseAppState();
}

class _VerseAppState extends State<VerseApp> {
  late final _themeMode = ValueNotifier(widget.initialTheme);

  void _setTheme(ThemeMode mode) {
    _themeMode.value = mode;
    widget.themeStore.save(mode);
  }

  @override
  void dispose() {
    _themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
        valueListenable: _themeMode,
        builder: (context, mode, _) => MaterialApp(
          title: 'Manhã e Paz',
          debugShowCheckedModeBanner: false,
          theme: appTheme(Brightness.light),
          darkTheme: appTheme(Brightness.dark),
          themeMode: mode,
          themeAnimationDuration: const Duration(milliseconds: 300),
          home: Builder(
            builder: (context) => HomeScreen(
              verses: widget.verses,
              library: widget.library,
              onOpenSettings: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    themeMode: _themeMode,
                    onThemeChanged: _setTheme,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
