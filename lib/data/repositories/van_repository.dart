import '../mock/mock_areas.dart';
import '../mock/mock_vans.dart';
import '../models/healthcare_van.dart';
import '../models/ncr_area.dart';
import '../models/service_category.dart';
import '../models/service_listing.dart';
import '../../l10n/app_localizations.dart';

/// Everything the public app asks about vans.
///
/// It reads the local mock fleet today. The methods are async and the return
/// types are plain models, so pointing them at an HTTP client later changes
/// this file and nothing else.
class VanRepository {
  const VanRepository();

  /// Connaught Place — the default map centre, and the stand-in for "you are
  /// here" until location permission is wired up.
  static const double defaultLatitude = 28.6315;
  static const double defaultLongitude = 77.2167;

  /// Mimics a network round trip so loading states are real.
  static const Duration _latency = Duration(milliseconds: 550);

  Future<List<HealthcareVan>> allVans() async {
    await Future<void>.delayed(_latency);
    return MockVans.all();
  }

  Future<HealthcareVan?> vanById(String id) async {
    for (final van in MockVans.all()) {
      if (van.id == id) return van;
    }
    return null;
  }

  /// Vans ordered by distance from a point, closest first.
  Future<List<HealthcareVan>> nearby({
    double latitude = defaultLatitude,
    double longitude = defaultLongitude,
    ServiceCategory? category,
    bool liveOnly = false,
    int? limit,
  }) async {
    await Future<void>.delayed(_latency);

    final vans = MockVans.all().where((van) {
      if (liveOnly && !van.isLive) return false;
      if (category != null && !van.offers(category)) return false;
      return true;
    }).toList();

    vans.sort(
      (a, b) => a
          .distanceKmFrom(latitude, longitude)
          .compareTo(b.distanceKmFrom(latitude, longitude)),
    );

    return limit == null ? vans : vans.take(limit).toList();
  }

  /// Free-text search over area, city, organisation, van name and service.
  ///
  /// [labels] carries the localisations so a category can be found by the
  /// name the reader actually sees. Without it the category names are simply
  /// not searched, rather than silently only matching English.
  Future<List<HealthcareVan>> search(String query, {AppText? labels}) async {
    await Future<void>.delayed(const Duration(milliseconds: 320));

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return MockVans.all();

    return MockVans.all().where((van) {
      return van.area.toLowerCase().contains(q) ||
          van.city.toLowerCase().contains(q) ||
          van.landmark.toLowerCase().contains(q) ||
          van.organisation.toLowerCase().contains(q) ||
          van.name.toLowerCase().contains(q) ||
          van.id.toLowerCase().contains(q) ||
          van.routeName.toLowerCase().contains(q) ||
          van.services.any(
            (s) =>
                s.name.toLowerCase().contains(q) ||
                (labels != null &&
                    s.category.label(labels).toLowerCase().contains(q)),
          );
    }).toList();
  }

  /// Every service running today, paired with its van and ordered by start
  /// time so the list reads like a timetable.
  Future<List<ServiceListing>> todaysServices({
    ServiceCategory? category,
    String? city,
  }) async {
    await Future<void>.delayed(_latency);

    final listings = <ServiceListing>[];
    for (final van in MockVans.all()) {
      if (van.status == VanStatus.offDuty) continue;
      if (city != null && van.city != city) continue;
      for (final service in van.services) {
        if (category != null && service.category != category) continue;
        listings.add(ServiceListing(service: service, van: van));
      }
    }

    listings.sort((a, b) => a.service.startTime.compareTo(b.service.startTime));
    return listings;
  }

  /// The categories currently on offer somewhere in the network.
  Future<List<ServiceCategory>> availableCategories() async {
    final categories = <ServiceCategory>{};
    for (final van in MockVans.all()) {
      if (van.status == VanStatus.offDuty) continue;
      categories.addAll(van.categories);
    }
    final ordered = ServiceCategory.values.where(categories.contains).toList();
    return ordered;
  }

  Future<List<NcrArea>> areas(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return MockAreas.all().where((a) => a.matches(query)).toList();
  }

  /// A quick count for the home screen header.
  Future<({int live, int total, int seeingPatients})> networkSummary() async {
    final vans = MockVans.all();
    return (
      live: vans.where((v) => v.isLive).length,
      total: vans.length,
      seeingPatients: vans.where((v) => v.isAcceptingPatients).length,
    );
  }
}
