import 'package:flutter/foundation.dart';

import '../models/feedback_entry.dart';

/// Feedback submitted in this session.
///
/// Held in memory only — there is no backend to send it to yet. When one
/// exists this store gains a client and nothing else changes.
class FeedbackStore extends ChangeNotifier {
  final List<FeedbackEntry> _entries = [];

  List<FeedbackEntry> get entries => List.unmodifiable(_entries.reversed);
  bool get isEmpty => _entries.isEmpty;
  int get count => _entries.length;

  FeedbackEntry submit({
    required int rating,
    required Set<FeedbackTopic> topics,
    required String comment,
    String? vanId,
    String? vanName,
  }) {
    final entry = FeedbackEntry(
      id: 'fb-${DateTime.now().millisecondsSinceEpoch}',
      rating: rating,
      topics: Set.unmodifiable(topics),
      comment: comment.trim(),
      submittedAgo: 'Just now',
      vanId: vanId,
      vanName: vanName,
    );

    _entries.add(entry);
    notifyListeners();
    return entry;
  }
}
