import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  static const debugHostKey = 'debugApiHost';

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;

  String? _debugHost;

  SettingsModel(
    this._prefs, {
    required this._dark,
    required this._city,
    this._debugHost,
  });

  String? get debugHost => _debugHost;

  Future<void> setDebugHost(String? host) async {
    if (host == null) {
      await _prefs.remove(debugHostKey);
    } else {
      await _prefs.setString(debugHostKey, host);
    }
    _debugHost = host;
    notifyListeners();
  }

  bool get dark => _dark;
  String? get city => _city;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();

    await _prefs.setBool('darkMode', value);
  }

  Future<void> setCity(String? value) async {
    _city = value;
    notifyListeners();

    if (value == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', value);
    }
  }
}
