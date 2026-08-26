import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../mock/mock_areas.dart';
import '../models/ncr_area.dart';
import '../repositories/van_repository.dart';

/// How the app came by the coordinates it is using.
enum LocationState {
  /// Not asked yet.
  idle,

  /// Waiting on the system prompt or a first fix.
  locating,

  /// A real fix from the device.
  live,

  /// Using the default centre because permission was refused, location is
  /// switched off, or no fix arrived.
  fallback,
}

/// What is standing between the app and a real fix. Decides what we can
/// offer someone: a retry is useless if the permission is off for good, and
/// opening app settings is the wrong screen if the phone's location is off.
enum LocationBlock {
  none,

  /// Location is switched off for the whole phone.
  serviceOff,

  /// Refused this time, but the prompt will appear again.
  denied,

  /// Refused for good. Only the settings screen can undo this.
  deniedForever,

  /// Allowed, but no fix arrived in time.
  noFix,
}

/// Where the person using the app is.
///
/// Everything distance-related reads from here. It never blocks: if the fix
/// is refused or slow the store falls back to the centre of the coverage area
/// so the app still works, just with approximate distances. Someone looking
/// for a free clinic should not be stopped by a permission dialog.
class LocationStore extends ChangeNotifier {
  LocationState _state = LocationState.idle;
  double _latitude = VanRepository.defaultLatitude;
  double _longitude = VanRepository.defaultLongitude;
  String? _message;
  LocationBlock _block = LocationBlock.none;

  /// Radius the device claims the fix is good to, in metres.
  double _accuracy = double.infinity;

  /// Name the phone's geocoder gives this spot, once it has answered.
  String? _placeName;
  String _placeCity = '';

  StreamSubscription<Position>? _refineSub;
  Timer? _refineTimer;

  /// Tight enough to stop asking. A van is found by walking to a street
  /// corner, so metres beyond this buy nothing and cost battery.
  static const double _goodEnough = 25;

  /// How long to keep sharpening before letting the receiver go.
  static const Duration _refineWindow = Duration(seconds: 20);

  /// Past this the fix is a neighbourhood, not a place, and no amount of
  /// waiting will tighten it.
  static const double _coarse = 500;

  LocationState get state => _state;

  /// What to do about the fallback, if anything can be done.
  LocationBlock get block => _block;

  /// Whether offering another try would achieve anything.
  bool get canRetry => _block != LocationBlock.deniedForever;
  double get latitude => _latitude;
  double get longitude => _longitude;
  bool get isLive => _state == LocationState.live;
  bool get isLocating => _state == LocationState.locating;

  /// Why the app is falling back, when it is.
  String? get message => _message;

  /// How tight the current fix is, in metres. Infinite until one arrives.
  double get accuracyMetres => _accuracy;

  /// Whether the fix is precise enough to trust for walking distances.
  bool get isPrecise => _accuracy <= 100;

  /// The nearest of the areas the app knows about.
  ///
  /// Only a fallback for the label now that the phone's own geocoder names
  /// the place: it has no distance limit, so from outside Delhi NCR it will
  /// still name whichever NCR area is least far away.
  NcrArea get nearestArea {
    NcrArea best = MockAreas.all().first;
    double bestDistance = double.infinity;
    for (final area in MockAreas.all()) {
      final d =
          (area.latitude - _latitude) * (area.latitude - _latitude) +
          (area.longitude - _longitude) * (area.longitude - _longitude);
      if (d < bestDistance) {
        bestDistance = d;
        best = area;
      }
    }
    return best;
  }

  /// Label for the home screen's location block. The geocoded name wins when
  /// there is one, because it is the actual place rather than the closest
  /// thing on our own short list.
  String get areaLabel => isLive
      ? (_placeName ?? nearestArea.name)
      : 'Connaught Place';

  String get cityLabel => isLive
      ? (_placeCity.isNotEmpty ? _placeCity : nearestArea.city)
      : 'New Delhi 110001';

  /// Asks for a fix. Safe to call repeatedly.
  Future<void> locate() async {
    if (_state == LocationState.locating) return;
    _set(LocationState.locating, null, _block);

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _fallback(
          'Location is switched off on this phone.',
          LocationBlock.serviceOff,
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return _fallback(
          'Location is turned off for ArogyaPath in Settings.',
          LocationBlock.deniedForever,
        );
      }
      if (permission == LocationPermission.denied) {
        return _fallback(
          'Showing vans around central Delhi instead.',
          LocationBlock.denied,
        );
      }

      // Android keeps the last fix any app received, which makes a good
      // stand-in while the real one is being worked out. But it is whatever
      // some other app asked for, whenever it asked: an hour-old fix from
      // across the city would show someone the wrong place and, worse, stay
      // there if the fresh read then timed out. Only take it if it is recent
      // and reasonably tight.
      final last = await Geolocator.getLastKnownPosition();
      if (last != null && _isUsable(last)) {
        _apply(last);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          // Distances to a van and the name of a locality both need real
          // precision. Anything less is a cell-tower guess that can land
          // kilometres out.
          accuracy: LocationAccuracy.best,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _apply(position);
      _refine();
    } catch (_) {
      // Timing out after the cached fix already landed is not a failure.
      // Falling back here would throw away a good position for a worse one.
      if (_state == LocationState.live) {
        _refine();
        return;
      }
      _fallback(
        'Could not get a location fix. Showing central Delhi.',
        LocationBlock.noFix,
      );
    }
  }

  /// Keeps listening after the first fix, and takes anything tighter.
  ///
  /// This is the part that was missing. A single reading is whatever the
  /// receiver had at that instant, typically tens or hundreds of metres out
  /// while it is still resolving. Satellite fixes converge over the next few
  /// seconds, which is why a maps app watches you sharpen from a blob to a
  /// dot rather than answering once and stopping. The stream is closed as
  /// soon as the fix is good enough, or after [_refineWindow], because
  /// holding the receiver open indefinitely is what drains a battery.
  void _refine() {
    _refineSub?.cancel();
    _refineTimer?.cancel();

    _refineSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 0,
          ),
        ).listen((position) {
          // Only ever move to a tighter fix, so a momentarily worse reading
          // cannot undo a good one.
          if (position.accuracy > 0 && position.accuracy < _accuracy) {
            _apply(position);
            if (position.accuracy <= _goodEnough) _stopRefining();
          }
        }, onError: (_) => _stopRefining());

    _refineTimer = Timer(_refineWindow, _settle);
  }

  /// Called when sharpening has run its course.
  ///
  /// If the fix is still coarse after twenty seconds of best-accuracy
  /// listening, the receiver is not the problem: on Android 12 and later
  /// someone can grant "Approximate" instead of "Precise", which pins the
  /// answer to a block or two whatever the app asks for. Nothing in the app
  /// can widen that, so say so and point at the one screen that can.
  void _settle() {
    _stopRefining();
    if (_state != LocationState.live) return;
    if (_accuracy <= _coarse) return;

    _message =
        'Your phone is only sharing an approximate location. '
        'Switch on precise location for ArogyaPath to see exact distances.';
    _block = LocationBlock.deniedForever;
    notifyListeners();
  }

  void _stopRefining() {
    _refineSub?.cancel();
    _refineSub = null;
    _refineTimer?.cancel();
    _refineTimer = null;
  }

  /// Takes a fix and looks up what the place is called.
  void _apply(Position position) {
    _latitude = position.latitude;
    _longitude = position.longitude;
    _accuracy = position.accuracy;
    _set(LocationState.live, null, LocationBlock.none);
    unawaited(_describe());
  }

  /// Asks the phone what this place is called.
  ///
  /// The app used to name the nearest of its own 38 known areas, which is
  /// only ever right if you happen to be standing in one of them: from
  /// anywhere else it confidently printed a locality kilometres away. The
  /// platform geocoder is the same one the maps app uses, runs on device,
  /// and needs no key. If it has nothing to say we fall back to the nearest
  /// known area, which is at least honest about being approximate.
  Future<void> _describe() async {
    final double lat = _latitude;
    final double lon = _longitude;
    try {
      final places = await placemarkFromCoordinates(lat, lon);
      // A later fix may have landed while this was in flight.
      if (lat != _latitude || lon != _longitude) return;
      if (places.isEmpty) return;

      final p = places.first;
      final String area = [
        p.subLocality,
        p.locality,
        p.name,
      ].firstWhere(
        (v) => v != null && v.trim().isNotEmpty,
        orElse: () => null,
      ) ?? '';
      final String city = [
        p.locality,
        p.subAdministrativeArea,
        p.administrativeArea,
      ].firstWhere(
        (v) => v != null && v.trim().isNotEmpty && v.trim() != area,
        orElse: () => null,
      ) ?? '';

      if (area.isEmpty) return;
      _placeName = area.trim();
      _placeCity = [
        if (city.isNotEmpty) city.trim(),
        if (p.postalCode != null && p.postalCode!.trim().isNotEmpty)
          p.postalCode!.trim(),
      ].join(' ');
      notifyListeners();
    } catch (_) {
      // Geocoding is a nicety. Without it the nearest known area still shows.
    }
  }

  /// Whether a cached fix is worth showing while the real one is found.
  ///
  /// Stale or vague enough and it is worse than the honest fallback, because
  /// it looks like a real answer.
  static bool _isUsable(Position position) {
    final age = DateTime.now().difference(position.timestamp).abs();
    return age < const Duration(minutes: 2) && position.accuracy <= 500;
  }

  /// Opens the phone's own location switch, for when it is off entirely.
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();

  /// Opens this app's permission screen, the only way back from a refusal
  /// that the system will not prompt for again.
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  /// Drops back to the default centre without ever leaving the UI stuck.
  void _fallback(String reason, LocationBlock block) {
    _stopRefining();
    _latitude = VanRepository.defaultLatitude;
    _longitude = VanRepository.defaultLongitude;
    _accuracy = double.infinity;
    _placeName = null;
    _placeCity = '';
    _set(LocationState.fallback, reason, block);
  }

  @override
  void dispose() {
    _stopRefining();
    super.dispose();
  }

  void _set(LocationState state, String? message, LocationBlock block) {
    _state = state;
    _message = message;
    _block = block;
    notifyListeners();
  }
}
