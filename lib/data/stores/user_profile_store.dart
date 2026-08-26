import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The public user's own details, kept on their phone.
///
/// ArogyaPath does not ask the public to make an account — the proposal is
/// explicit that beneficiaries just find vans. But a name and a photo make
/// the app feel like theirs, so both are stored locally and never sent
/// anywhere. Clearing the app clears them.
class UserProfileStore extends ChangeNotifier {
  UserProfileStore({this.keyPrefix = 'profile'});

  /// Namespaces the stored keys so the public user's details and a staff
  /// member's photo can live on the same phone without overwriting each
  /// other. A shared van handset may carry both.
  final String keyPrefix;

  String get _nameKey => '${keyPrefix}_name';
  String get _photoKey => '${keyPrefix}_photo_path';

  String? _name;
  String? _photoPath;
  bool _loaded = false;

  String? get name => (_name?.trim().isEmpty ?? true) ? null : _name!.trim();
  String? get photoPath => _photoPath;
  bool get isLoaded => _loaded;
  bool get hasName => name != null;

  /// The photo file, when one was chosen and still exists on disk.
  File? get photoFile {
    final path = _photoPath;
    if (path == null) return null;
    final file = File(path);
    return file.existsSync() ? file : null;
  }

  /// What to greet this person with.
  String get displayName => name ?? 'Guest';

  /// Initials for the avatar fallback.
  String get initials {
    final value = name;
    if (value == null) return '';
    final parts = value.split(RegExp(r'\s+'))..removeWhere((p) => p.isEmpty);
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey);
    _photoPath = prefs.getString(_photoKey);
    _loaded = true;
    notifyListeners();
  }

  Future<void> save({String? name, String? photoPath}) async {
    _name = name;
    _photoPath = photoPath;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    if (name == null || name.trim().isEmpty) {
      await prefs.remove(_nameKey);
    } else {
      await prefs.setString(_nameKey, name.trim());
    }
    if (photoPath == null) {
      await prefs.remove(_photoKey);
    } else {
      await prefs.setString(_photoKey, photoPath);
    }
  }

  Future<void> clear() => save(name: null, photoPath: null);
}
