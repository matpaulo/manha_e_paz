import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'favorite_button.dart';
import 'favorites_screen.dart';
import 'history_screen.dart';
import 'library.dart';
import 'period.dart';
import 'share_screen.dart';
import 'theme.dart';
import 'verse.dart';
import 'verse_selector.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.verses,
    required this.library,
    required this.onOpenSettings,
    this.clock = DateTime.now,
  });

  final List<Verse> verses;
  final Library library;
  final VoidCallback onOpenSettings;
  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late DateTime _now = widget.clock();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _record();
    // Atualiza se o período mudar com o app aberto.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    setState(() => _now = widget.clock());
    _record();
  }

  void _record() =>
      widget.library.record(selectVerse(widget.verses, _now).id, _now);

  void _open(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = textColorFor(brightness);
    final verse = selectVerse(widget.verses, _now);

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradientFor(periodOf(_now), brightness),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    key: const Key('open-history'),
                    onPressed: () => _open(HistoryScreen(
                        verses: widget.verses, library: widget.library)),
                    icon: Icon(Icons.history, color: color),
                    tooltip: 'Histórico',
                  ),
                  IconButton(
                    key: const Key('open-favorites'),
                    onPressed: () => _open(FavoritesScreen(
                        verses: widget.verses, library: widget.library)),
                    icon: Icon(Icons.bookmarks_outlined, color: color),
                    tooltip: 'Favoritos',
                  ),
                  IconButton(
                    key: const Key('open-settings'),
                    onPressed: widget.onOpenSettings,
                    icon: Icon(Icons.settings_outlined, color: color),
                    tooltip: 'Configurações',
                  ),
                ],
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Text(
                          verse.text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: color,
                            fontSize: 28,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '${verse.reference} · BLIVRE',
                          style: TextStyle(color: color, fontSize: 16),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          verse.reflection,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: color,
                            fontSize: 17,
                            height: 1.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FavoriteButton(
                              key: const Key('favorite-today'),
                              library: widget.library,
                              verseId: verse.id,
                              color: color,
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              key: const Key('share-today'),
                              color: color,
                              icon: const Icon(Icons.share_outlined),
                              tooltip: 'Compartilhar',
                              onPressed: () => _open(ShareScreen(
                                verse: verse,
                                period: periodOf(_now),
                                showWatermark: !widget.library.isPremium,
                              )),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
