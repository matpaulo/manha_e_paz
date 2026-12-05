class Verse {
  const Verse({
    required this.id,
    required this.reference,
    required this.text,
    required this.reflection,
    required this.periods,
    required this.themes,
    required this.dayOfYear,
  });

  factory Verse.fromJson(Map<String, dynamic> json) => Verse(
        id: json['id'] as String,
        reference: json['reference'] as String,
        text: json['text'] as String,
        reflection: json['reflection'] as String,
        periods: Set<String>.from(json['periods'] as List),
        themes: Set<String>.from(json['themes'] as List),
        dayOfYear: json['day_of_year'] as int,
      );

  final String id;
  final String reference;
  final String text;
  final String reflection;
  final Set<String> periods;
  final Set<String> themes;
  final int dayOfYear;
}
