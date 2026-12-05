import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manha_e_paz/main.dart';
import 'package:manha_e_paz/period.dart';
import 'package:manha_e_paz/verse.dart';
import 'package:manha_e_paz/verse_selector.dart';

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

  testWidgets('Home mostra a referência e alterna o tema', (tester) async {
    await tester.pumpWidget(VerseApp(verses: verses));
    expect(find.textContaining('BLIVRE'), findsOneWidget);
    await tester.tap(find.byTooltip('Tema automático'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tema claro'), findsOneWidget);
  });
}
