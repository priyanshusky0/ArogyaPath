import '../models/ncr_area.dart';

/// The localities ArogyaPath covers, used by area search.
class MockAreas {
  const MockAreas._();

  static List<NcrArea> all() => List.unmodifiable(_areas);

  /// The six cities in the MVP's coverage area, in the order they are shown.
  static const List<String> cities = [
    'Delhi',
    'Noida',
    'Greater Noida',
    'Ghaziabad',
    'Gurugram',
    'Faridabad',
  ];

  static const List<NcrArea> _areas = [
    // Delhi
    NcrArea(name: 'Seelampur', city: 'Delhi', latitude: 28.6702, longitude: 77.2775),
    NcrArea(name: 'Jafrabad', city: 'Delhi', latitude: 28.6829, longitude: 77.2795),
    NcrArea(name: 'Shastri Park', city: 'Delhi', latitude: 28.6684, longitude: 77.2549),
    NcrArea(name: 'Karol Bagh', city: 'Delhi', latitude: 28.6519, longitude: 77.1905),
    NcrArea(name: 'Paharganj', city: 'Delhi', latitude: 28.6450, longitude: 77.2120),
    NcrArea(name: 'Patel Nagar', city: 'Delhi', latitude: 28.6560, longitude: 77.1680),
    NcrArea(name: 'Dwarka', city: 'Delhi', latitude: 28.5921, longitude: 77.0460),
    NcrArea(name: 'Palam', city: 'Delhi', latitude: 28.5890, longitude: 77.0800),
    NcrArea(name: 'Jamia Nagar', city: 'Delhi', latitude: 28.5622, longitude: 77.2861),
    NcrArea(name: 'Okhla', city: 'Delhi', latitude: 28.5580, longitude: 77.2930),
    NcrArea(name: 'Sarita Vihar', city: 'Delhi', latitude: 28.5290, longitude: 77.2900),
    NcrArea(name: 'Rohini', city: 'Delhi', latitude: 28.7042, longitude: 77.1025),
    NcrArea(name: 'Mangolpuri', city: 'Delhi', latitude: 28.6900, longitude: 77.0700),
    NcrArea(name: 'Sultanpuri', city: 'Delhi', latitude: 28.6960, longitude: 77.0620),
    NcrArea(name: 'Sangam Vihar', city: 'Delhi', latitude: 28.4952, longitude: 77.2385),
    NcrArea(name: 'Deoli', city: 'Delhi', latitude: 28.4900, longitude: 77.2440),
    NcrArea(name: 'Tigri', city: 'Delhi', latitude: 28.5010, longitude: 77.2440),

    // Noida
    NcrArea(name: 'Sector 62', city: 'Noida', latitude: 28.6280, longitude: 77.3649),
    NcrArea(name: 'Sector 71', city: 'Noida', latitude: 28.6060, longitude: 77.3760),
    NcrArea(name: 'Sector 18', city: 'Noida', latitude: 28.5706, longitude: 77.3261),
    NcrArea(name: 'Sector 27', city: 'Noida', latitude: 28.5790, longitude: 77.3230),
    NcrArea(name: 'Sector 15', city: 'Noida', latitude: 28.5850, longitude: 77.3110),
    NcrArea(name: 'Sector 5', city: 'Noida', latitude: 28.5830, longitude: 77.3130),

    // Greater Noida
    NcrArea(name: 'Knowledge Park II', city: 'Greater Noida', latitude: 28.4744, longitude: 77.5040),
    NcrArea(name: 'Surajpur', city: 'Greater Noida', latitude: 28.4700, longitude: 77.5100),
    NcrArea(name: 'Kasna', city: 'Greater Noida', latitude: 28.4530, longitude: 77.5290),

    // Ghaziabad
    NcrArea(name: 'Vaishali', city: 'Ghaziabad', latitude: 28.6420, longitude: 77.3390),
    NcrArea(name: 'Indirapuram', city: 'Ghaziabad', latitude: 28.6440, longitude: 77.3720),
    NcrArea(name: 'Kaushambi', city: 'Ghaziabad', latitude: 28.6450, longitude: 77.3220),
    NcrArea(name: 'Loni', city: 'Ghaziabad', latitude: 28.7530, longitude: 77.2870),

    // Gurugram
    NcrArea(name: 'Sector 29', city: 'Gurugram', latitude: 28.4670, longitude: 77.0700),
    NcrArea(name: 'Sikanderpur', city: 'Gurugram', latitude: 28.4815, longitude: 77.0940),
    NcrArea(name: 'Sector 10A', city: 'Gurugram', latitude: 28.4530, longitude: 77.0330),
    NcrArea(name: 'Sohna Road', city: 'Gurugram', latitude: 28.4089, longitude: 77.0400),
    NcrArea(name: 'Sector 47', city: 'Gurugram', latitude: 28.4260, longitude: 77.0430),

    // Faridabad
    NcrArea(name: 'Sector 15', city: 'Faridabad', latitude: 28.4020, longitude: 77.3100),
    NcrArea(name: 'NIT', city: 'Faridabad', latitude: 28.3800, longitude: 77.3100),
    NcrArea(name: 'Ballabhgarh', city: 'Faridabad', latitude: 28.3400, longitude: 77.3200),
  ];
}
