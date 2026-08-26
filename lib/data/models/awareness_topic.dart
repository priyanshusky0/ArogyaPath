import 'package:flutter/material.dart';

import 'service_category.dart';

/// A block of guidance inside an awareness topic.
class AwarenessSection {
  const AwarenessSection({
    required this.heading,
    required this.points,
    this.note,
  });

  final String heading;
  final List<String> points;

  /// A line that needs to stand apart — a myth being corrected, or a
  /// reassurance someone needs before they act.
  final String? note;
}

/// One step of the awareness flow.
///
/// Every topic ends by pointing at something a person can actually do, which
/// is why [action] and [linkedCategory] exist: reading about testing should
/// lead to a van that tests.
class AwarenessTopic {
  const AwarenessTopic({
    required this.id,
    required this.step,
    required this.title,
    required this.summary,
    required this.icon,
    required this.sections,
    this.action,
    this.linkedCategory,
    this.isSensitive = false,
  });

  final String id;

  /// Position in the awareness journey, 1–8.
  final int step;
  final String title;
  final String summary;
  final IconData icon;
  final List<AwarenessSection> sections;

  /// Label for the button at the end, e.g. `Find a testing van near me`.
  final String? action;

  /// The service the action should search for.
  final ServiceCategory? linkedCategory;

  /// Marks content people may want to read privately.
  final bool isSensitive;
}
