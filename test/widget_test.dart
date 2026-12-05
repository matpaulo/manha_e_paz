import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manha_e_paz/library.dart';
import 'package:manha_e_paz/main.dart';
import 'package:manha_e_paz/period.dart';
import 'package:manha_e_paz/theme_store.dart';
import 'package:manha_e_paz/verse.dart';
import 'package:manha_e_paz/verse_selector.dart';

class MemoryThemeStore implements ThemeStore {
  ThemeMode mode = ThemeMode.system;

  @override
  Future<ThemeMode> load() async => mode;

  @override
  Future<void> save(ThemeMode value) async => mode = value;
}

class MemoryListStore implements ListStore {
  final data = <String, List<String>>{};

  @override
  Future<List<String>> read(String key) async => List.of(data[key] ?? []);

  @override
  Future<void> write(String key, List<String> value) async => data[key] = value;
}

void main() {
  final verses = (jsonDecode(File('assets/verses.json').readAsStringSync())
          as List)
      .map((e) => Verse.fromJson(e as Map<String, dynamic>))
      .toList();

  test('limites dos períodos', () {
    Period at(int h, [int m = 0]) => periodOf(DateTime(2026, 12, 5, h, m));
    expect(at(0), Period.madrugada);
    expect(at(4, 59), Period.madrugada);
    expect(at(5), Period.manha);
    expect(at(12), Period.tarde);
    expect(at(18), Period.noite);
    expect(at(23, 59), Period.noite);
  });

  test('mesma data e período dão o mesmo versículo', () {
    final a = selectVerse(verses, DateTime(2026, 12, 5, 6));
    final b = selectVerse(verses, DateTime(2026, 12, 5, 11));
    expect(a.id, b.id);
    expect(a.periods, contains('manha'));
  });

  test('respeita o tema escolhido', () {
    final v = selectVerse(verses, DateTime(2026, 12, 5, 20), themes: {'luto'});
    expect(v.themes, contains('luto'));
  });

  test('sem combinação usa o dia do ano; dia 366 repete o 1', () {
    Verse pick(DateTime d) => selectVerse(verses, d, themes: {'inexistente'});
    expect(pick(DateTime(2026, 1, 2, 9)).dayOfYear, 2);
    expect(pick(DateTime(2028, 12, 31, 9)).dayOfYear, 1);
  });

  testWidgets('salva o tema e mostra os créditos', (tester) async {
    final store = MemoryThemeStore();
    await tester.pumpWidget(VerseApp(
      verses: verses,
      themeStore: store,
      library: await Library.load(MemoryListStore()),
    ));
    expect(find.textContaining('BLIVRE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();
    expect(store.mode, ThemeMode.dark);

    await tester.tap(find.text('Créditos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Diego Santos'), findsOneWidget);
  });

  test('plano grátis guarda no máximo 10 favoritos', () async {
    final store = MemoryListStore();
    final library = await Library.load(store);
    for (var i = 0; i < freeFavoritesLimit; i++) {
      expect(library.toggleFavorite('v$i'), isTrue);
    }
    expect(library.toggleFavorite('extra'), isFalse);
    expect(library.toggleFavorite('v0'), isTrue); // remover sempre pode
    expect(library.toggleFavorite('extra'), isTrue);
    final reloaded = await Library.load(store);
    expect(reloaded.favoriteIds.first, 'extra');
  });

  test('histórico grátis mostra 7 dias e não repete', () async {
    final library = await Library.load(MemoryListStore());
    library.record('antigo', DateTime(2026, 11, 28, 9));
    library.record('limite', DateTime(2026, 11, 29, 9));
    library.record('hoje', DateTime(2026, 12, 5, 9));
    library.record('hoje', DateTime(2026, 12, 5, 10));

    final now = DateTime(2026, 12, 5, 12);
    expect(library.history(now).map((e) => e.verseId), ['hoje', 'limite']);
    library.isPremium = true;
    expect(library.history(now), hasLength(3));
  });

  testWidgets('favoritar mostra o versículo nos favoritos', (tester) async {
    final library = await Library.load(MemoryListStore());
    await tester.pumpWidget(VerseApp(
      verses: verses,
      themeStore: MemoryThemeStore(),
      library: library,
    ));
    final heart = find.byKey(const Key('favorite-today'));
    await tester.ensureVisible(heart);
    await tester.tap(heart);
    await tester.pumpAndSettle();
    expect(library.favoriteIds, hasLength(1));

    await tester.tap(find.byKey(const Key('open-favorites')));
    await tester.pumpAndSettle();
    expect(find.textContaining('BLIVRE'), findsOneWidget);
  });

  testWidgets('card grátis tem marca d\'água e crédito', (tester) async {
    await tester.pumpWidget(VerseApp(
      verses: verses,
      themeStore: MemoryThemeStore(),
      library: await Library.load(MemoryListStore()),
    ));
    final share = find.byKey(const Key('share-today'));
    await tester.ensureVisible(share);
    await tester.tap(share);
    await tester.pumpAndSettle();
    expect(find.text('Manhã e Paz'), findsOneWidget);
    expect(find.textContaining('BLIVRE'), findsOneWidget);
  });
}
