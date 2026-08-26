import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which language the app is in.
///
/// Kept on the phone rather than in an account, because the choice belongs to
/// whoever is holding it: a van is shared between operators, and a public user
/// has no account at all. Defaults to the phone's own language when that is
/// one we speak, so most people never have to find this setting.
class LocaleStore extends ChangeNotifier {
  static const String _key = 'arogyapath.locale';

  static const List<Locale> supported = [Locale('en'), Locale('hi')];

  Locale? _locale;

  /// Null means follow the phone. [MaterialApp] resolves that against
  /// [supported] for us.
  Locale? get locale => _locale;

  /// What is actually on screen, for ticking the right row in the picker.
  String languageCode(BuildContext context) =>
      _locale?.languageCode ?? Localizations.localeOf(context).languageCode;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_key);
      if (code != null && supported.any((l) => l.languageCode == code)) {
        _locale = Locale(code);
        notifyListeners();
      }
    } catch (_) {
      // A missing preference is not worth failing a launch over.
    }
  }

  Future<void> set(Locale locale) async {
    if (_locale?.languageCode == locale.languageCode) return;
    _locale = locale;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, locale.languageCode);
    } catch (_) {
      // The app is already in the new language; persistence is a bonus.
    }
  }
}
