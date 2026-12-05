import 'period.dart';
import 'verse.dart';

/// Mesma data, período e temas sempre resultam no mesmo versículo.
Verse selectVerse(
  List<Verse> verses,
  DateTime now, {
  Set<String> themes = const {},
}) {
  assert(verses.isNotEmpty);
  final period = periodOf(now);
  final candidates = verses
      .where((v) =>
          v.periods.contains(period.name) &&
          (themes.isEmpty || v.themes.any(themes.contains)))
      .toList();

  // Datas em UTC evitam erros de contagem com horário de verão.
  final today = DateTime.utc(now.year, now.month, now.day);

  if (candidates.isEmpty) {
    final dayOfYear = today.difference(DateTime.utc(now.year)).inDays + 1;
    // O dia 366 repete o versículo 1.
    final wanted = dayOfYear > 365 ? 1 : dayOfYear;
    // Enquanto houver menos de 365 versículos, a lista é repetida em ciclo.
    return verses.firstWhere(
      (v) => v.dayOfYear == wanted,
      orElse: () => verses[(wanted - 1) % verses.length],
    );
  }

  final dayNumber = today.difference(DateTime.utc(2026)).inDays;
  return candidates[dayNumber % candidates.length];
}
