import '../../l10n/app_localizations.dart';

/// What a piece of feedback is about.
///
/// The proposal asks for a feedback mechanism so organisations can see how
/// their vans are actually experienced. These topics are the things a
/// beneficiary can reasonably judge from a visit.
enum FeedbackTopic {
  serviceQuality,
  waitingTime,
  staffBehaviour,
  medicineAvailability,
  timingAccuracy,
  information,
}

extension FeedbackTopicX on FeedbackTopic {
  String label(AppText t) => switch (this) {
    FeedbackTopic.serviceQuality => t.topicServiceQuality,
    FeedbackTopic.waitingTime => t.topicWaitingTime,
    FeedbackTopic.staffBehaviour => t.topicStaffBehaviour,
    FeedbackTopic.medicineAvailability => t.topicMedicines,
    FeedbackTopic.timingAccuracy => t.topicTiming,
    FeedbackTopic.information => t.topicInformation,
  };
}

/// One piece of feedback left by a beneficiary.
class FeedbackEntry {
  const FeedbackEntry({
    required this.id,
    required this.rating,
    required this.topics,
    required this.comment,
    required this.submittedAgo,
    this.vanId,
    this.vanName,
  });

  final String id;

  /// 1–5.
  final int rating;
  final Set<FeedbackTopic> topics;
  final String comment;

  /// Human-readable age, e.g. `Just now`.
  final String submittedAgo;

  /// Null when the feedback is about the app rather than a specific van.
  final String? vanId;
  final String? vanName;

  String subject(AppText t) => vanName ?? t.feedbackAboutApp;
}
