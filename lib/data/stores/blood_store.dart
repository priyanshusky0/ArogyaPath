import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/blood_bank.dart';

/// What this phone knows about its owner and blood.
///
/// The blood group is kept on the phone, next to the name and photo in
/// [UserProfileStore] and for the same reason: the public app has no account,
/// and asking someone to pick their group every single time they open the
/// screen is asking them to do it while they are already worried.
///
/// Requests are session-only. There is no backend to send them to yet; when
/// there is, this store gains a client and nothing above it changes.
///
/// Only the receiving side records anything. Giving blood is a matter of
/// reading where the camp is and turning up, so there is nothing to keep.
class BloodStore extends ChangeNotifier {
  static const String _groupKey = 'arogyapath.blood_group';

  BloodIntent _intent = BloodIntent.donate;
  BloodGroup? _group;
  final List<BloodRequest> _requests = [];

  int _reference = 0;

  BloodIntent get intent => _intent;

  /// Null until this person says. Nothing on the screen guesses it.
  BloodGroup? get group => _group;
  bool get hasGroup => _group != null;

  List<BloodRequest> get requests => List.unmodifiable(_requests.reversed);

  void setIntent(BloodIntent intent) {
    if (_intent == intent) return;
    _intent = intent;
    notifyListeners();
  }

  Future<void> setGroup(BloodGroup? group) async {
    if (_group == group) return;
    _group = group;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      if (group == null) {
        await prefs.remove(_groupKey);
      } else {
        await prefs.setString(_groupKey, group.name);
      }
    } catch (_) {
      // The group is already selected on screen; persistence is a bonus.
    }
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? name = prefs.getString(_groupKey);
      if (name == null) return;
      for (final group in BloodGroup.values) {
        if (group.name == name) {
          _group = group;
          notifyListeners();
          return;
        }
      }
    } catch (_) {
      // A missing preference is not worth failing a launch over.
    }
  }

  /// Records an ask for units and hands back the slip.
  ///
  /// The reference is what an AIIMS counter is given, so it is short enough
  /// to read down a phone line: `AP-R-0042`.
  BloodRequest submit({
    required BloodGroup group,
    required String name,
    required String mobile,
    required String place,
    required int units,
  }) {
    _reference++;
    final request = BloodRequest(
      reference: 'AP-R-${_reference.toString().padLeft(4, '0')}',
      group: group,
      name: name.trim(),
      mobile: mobile.trim(),
      place: place,
      units: units,
    );

    _requests.add(request);
    notifyListeners();
    return request;
  }
}
