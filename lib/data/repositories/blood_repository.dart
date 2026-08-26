import '../mock/mock_blood_bank.dart';
import '../models/blood_bank.dart';

/// Everything the blood bank screen asks for.
///
/// Reads the local AIIMS mock today. Like [VanRepository] the methods are
/// async and return plain models, so the eRaktKosh client that eventually
/// backs them changes this file and nothing above it.
class BloodRepository {
  const BloodRepository();

  /// Mimics a network round trip, so the loading state on the availability
  /// list is a real one rather than a flash.
  static const Duration _latency = Duration(milliseconds: 480);

  /// AIIMS centres, closest first.
  ///
  /// When [group] is given the list is ordered by whether a centre can
  /// actually help before it is ordered by distance: a bank two kilometres
  /// away with nothing on the shelf is not the nearest one.
  Future<List<BloodBankCentre>> centres({
    required double latitude,
    required double longitude,
    BloodGroup? group,
  }) async {
    await Future<void>.delayed(_latency);

    final centres = MockBloodBank.centres().toList();
    centres.sort((a, b) {
      if (group != null) {
        final bool aHas = a.hasStockFor(group);
        final bool bHas = b.hasStockFor(group);
        if (aHas != bHas) return aHas ? -1 : 1;
      }
      return a
          .distanceKmFrom(latitude, longitude)
          .compareTo(b.distanceKmFrom(latitude, longitude));
    });
    return centres;
  }

  /// Camps a donor can turn up to, soonest first. The mock list is already
  /// in date order, so this preserves it.
  Future<List<BloodDrive>> drives({
    required double latitude,
    required double longitude,
  }) async {
    await Future<void>.delayed(_latency);
    return MockBloodBank.drives();
  }

  /// What the network holds for one group, across every AIIMS centre.
  Future<({int units, int centres, BloodStockLevel level})> networkStock(
    BloodGroup group,
  ) async {
    final all = MockBloodBank.centres();
    final int units = all.fold(0, (sum, c) => sum + c.unitsFor(group));
    final int centres = all.where((c) => c.hasStockFor(group)).length;

    // The network reads better than any one shelf: three units at each of
    // three banks is a different situation from three units in total.
    final BloodStockLevel level = switch (units) {
      0 => BloodStockLevel.critical,
      < 10 => BloodStockLevel.low,
      < 30 => BloodStockLevel.adequate,
      _ => BloodStockLevel.plenty,
    };

    return (units: units, centres: centres, level: level);
  }

  /// Compatible groups that are actually on a shelf somewhere right now.
  ///
  /// This is the answer to the question a relative is really asking: not
  /// "is there B-negative", but "is there anything that will work".
  Future<List<BloodGroup>> compatibleInStock(BloodGroup group) async {
    final all = MockBloodBank.centres();
    return group.canReceiveFrom
        .where((g) => all.any((c) => c.hasStockFor(g)))
        .toList();
  }
}
