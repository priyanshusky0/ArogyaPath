import 'healthcare_van.dart';
import 'van_service.dart';

/// A service paired with the van running it.
///
/// Today's Services and search results are lists of these — a service on its
/// own is not useful to the public without knowing where to go for it.
class ServiceListing {
  const ServiceListing({required this.service, required this.van});

  final VanService service;
  final HealthcareVan van;

  String get where => '${van.area}, ${van.city}';
}
