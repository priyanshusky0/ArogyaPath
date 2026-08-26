import 'package:flutter/foundation.dart';

import '../mock/mock_equipment.dart';
import '../models/equipment_item.dart';

/// What the van is carrying, and what condition it is in.
///
/// The operator marks each item during the shift. Anything not usable is what
/// the organisation needs to know about first, so that count is kept to hand
/// rather than recalculated by every screen that wants it.
class EquipmentStore extends ChangeNotifier {
  List<EquipmentItem> _items = MockEquipment.all();

  /// Set when the operator saves, so the screen can say so rather than
  /// leaving them wondering whether it took.
  DateTime? _savedAt;

  /// Changes made since the last save.
  bool _dirty = false;

  List<EquipmentItem> get items => List.unmodifiable(_items);
  DateTime? get savedAt => _savedAt;
  bool get hasUnsavedChanges => _dirty;

  /// Items in a group, in the order they were declared.
  List<EquipmentItem> byGroup(EquipmentGroup group) =>
      _items.where((item) => item.group == group).toList();

  int get availableCount =>
      _items.where((i) => i.status == EquipmentStatus.available).length;

  /// Anything low, missing or being repaired. The number the operator is
  /// asked about.
  int get needsAttentionCount =>
      _items.where((i) => i.status != EquipmentStatus.available).length;

  /// Nothing that would stop the van running its services.
  bool get isVanEquipped => _items.every((i) => i.status.isUsable);

  void setStatus(String id, EquipmentStatus status) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].status == status) return;

    _items = [..._items]..[index] = _items[index].copyWith(status: status);
    _dirty = true;
    notifyListeners();
  }

  /// Commits the shift's changes. No backend to write to yet, so this records
  /// that the operator has confirmed the list rather than sending anything.
  void save() {
    _savedAt = DateTime.now();
    _dirty = false;
    notifyListeners();
  }

  /// Back to the starting list, for the end of a shift.
  void reset() {
    _items = MockEquipment.all();
    _savedAt = null;
    _dirty = false;
    notifyListeners();
  }
}
