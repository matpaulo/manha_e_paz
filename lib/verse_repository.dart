import 'dart:convert';

import 'package:flutter/services.dart';

import 'verse.dart';

Future<List<Verse>> loadVerses() async {
  final raw = await rootBundle.loadString('assets/verses.json');
  return (jsonDecode(raw) as List)
      .map((e) => Verse.fromJson(e as Map<String, dynamic>))
      .toList();
}
