import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'period.dart';

const freeFavoritesLimit = 10;
const freeHistoryDays = 7;

abstract class ListStore {
  Future<List<String>> read(String key);
  Future<void> write(String key, List<String> value);
}

class PrefsListStore implements ListStore {
  final _prefs = SharedPreferencesAsync();

  @override
  Future<List<String>> read(String key) async =>
      await _prefs.getStringList(key) ?? [];

  @override
  Future<void> write(String key, List<String> value) =>
      _prefs.setStringList(key, value);
}

class HistoryEntry {
  const HistoryEntry(this.date, this.period, this.verseId);

  /// Formato salvo: 2026-12-05|manha|sl-23-1
  factory HistoryEntry.parse(String raw) {
    final parts = raw.split('|');
    return HistoryEntry(
      DateTime.parse(parts[0]),
      Period.values.byName(parts[1]),
      parts[2],
    );
  }

  final DateTime date;
  final Period period;
  final String verseId;

  String encode() =>
      '${date.toIso8601String().substring(0, 10)}|${period.name}|$verseId';
}

/// Favoritos e histórico, guardados no aparelho.
class Library extends ChangeNotifier {
  Library._(this._store, this._favorites, this._history);

  static const _favoritesKey = 'favorites';
  static const _historyKey = 'history';

  static Future<Library> load(ListStore store) async => Library._(
        store,
        await store.read(_favoritesKey),
        await store.read(_historyKey),
      );

  final ListStore _store;
  final List<String> _favorites;
  final List<String> _history;

  /// Será ligado ao RevenueCat na etapa de assinaturas.
  bool isPremium = false;

  /// Mais recentes primeiro.
  List<String> get favoriteIds => _favorites.reversed.toList();

  bool isFavorite(String id) => _favorites.contains(id);

  /// Retorna false se o limite do plano grátis impediu a inclusão.
  bool toggleFavorite(String id) {
    if (!_favorites.remove(id)) {
      if (!isPremium && _favorites.length >= freeFavoritesLimit) return false;
      _favorites.add(id);
    }
    _store.write(_favoritesKey, List.of(_favorites));
    notifyListeners();
    return true;
  }

  void record(String verseId, DateTime now) {
    final entry = HistoryEntry(now, periodOf(now), verseId).encode();
    if (_history.contains(entry)) return;
    _history.add(entry);
    _store.write(_historyKey, List.of(_history));
    notifyListeners();
  }

  /// Mais recentes primeiro. No grátis, hoje e os 6 dias anteriores.
  /// Nada é apagado: o premium libera o que já foi registrado.
  List<HistoryEntry> history(DateTime now) {
    final oldest = DateTime(now.year, now.month, now.day - freeHistoryDays + 1);
    return _history.reversed
        .map(HistoryEntry.parse)
        .where((e) => isPremium || !e.date.isBefore(oldest))
        .toList();
  }
}
