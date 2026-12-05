import 'dart:async';

import 'package:flutter/material.dart';

import 'period.dart';
import 'theme.dart';
import 'verse.dart';
import 'verse_selector.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.verses,
    required this.themeMode,
    required this.onCycleTheme,
    this.clock = DateTime.now,
  });

  final List<Verse> verses;
  final ThemeMode themeMode;
  final VoidCallback onCycleTheme;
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
    // Atualiza se o período mudar com o app aberto.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() => setState(() => _now = widget.clock());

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
    final (icon, label) = switch (widget.themeMode) {
      ThemeMode.system => (Icons.brightness_auto, 'Tema automático'),
      ThemeMode.light => (Icons.light_mode, 'Tema claro'),
      ThemeMode.dark => (Icons.dark_mode, 'Tema escuro'),
    };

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
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: widget.onCycleTheme,
                  icon: Icon(icon, color: color),
                  tooltip: label,
                ),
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
