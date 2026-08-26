/// A searchable locality in the ArogyaPath coverage area.
class NcrArea {
  const NcrArea({
    required this.name,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String city;
  final double latitude;
  final double longitude;

  String get fullName => '$name, $city';

  /// Loose match so `seelam`, `Seelampur` and `delhi` all find something.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || city.toLowerCase().contains(q);
  }
}
