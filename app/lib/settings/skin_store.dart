import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../clock/clock_skins.dart';

/// Salvataggio dello stile scelto.
abstract class SkinStorage {
  Future<ClockSkin?> load();
  Future<void> save(ClockSkin skin);
}

class SharedPrefsSkinStorage implements SkinStorage {
  static const _key = 'skin.v1';

  @override
  Future<ClockSkin?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_key);
    if (name == null) return null;
    for (final s in ClockSkin.values) {
      if (s.name == name) return s;
    }
    return null;
  }

  @override
  Future<void> save(ClockSkin skin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, skin.name);
  }
}

/// Stile corrente dell'app. Di default lo stile notturno.
class SkinStore extends ChangeNotifier {
  SkinStore(this._storage);

  final SkinStorage _storage;
  ClockSkin _skin = ClockSkin.night;

  ClockSkin get skin => _skin;

  Future<void> load() async {
    _skin = await _storage.load() ?? ClockSkin.night;
    notifyListeners();
  }

  Future<void> select(ClockSkin skin) async {
    if (skin == _skin) return;
    _skin = skin;
    notifyListeners();
    await _storage.save(skin);
  }

  /// Passa allo stile successivo (usato toccando il quadrante).
  Future<void> next() =>
      select(ClockSkin.values[(_skin.index + 1) % ClockSkin.values.length]);
}
