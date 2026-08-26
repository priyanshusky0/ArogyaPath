import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_feedback.dart';

/// Hand-offs to the rest of the phone.
///
/// Each one fails quietly into a message rather than an exception — a person
/// trying to call a helpline should never meet a stack trace.
class ExternalActions {
  const ExternalActions._();

  /// Opens the dialler with the number filled in. It does not place the call,
  /// so nobody dials an emergency line by accident.
  static Future<void> dial(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    if (!context.mounted) return;
    await Clipboard.setData(ClipboardData(text: number));
    if (!context.mounted) return;
    AppFeedback.info(context, 'No dialler here. $number copied instead.');
  }

  /// Opens the phone's maps app pointed at a van.
  static Future<void> directions(
    BuildContext context, {
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    final geo = Uri.parse(
      'geo:$latitude,$longitude?q=$latitude,$longitude(${Uri.encodeComponent(label)})',
    );
    if (await canLaunchUrl(geo)) {
      await launchUrl(geo);
      return;
    }

    final web = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    if (await canLaunchUrl(web)) {
      await launchUrl(web, mode: LaunchMode.externalApplication);
      return;
    }

    if (!context.mounted) return;
    AppFeedback.info(context, 'No maps app found on this phone.');
  }

  /// Copies text and says so. Used for sharing awareness information and
  /// saving helpline numbers.
  static Future<void> copy(
    BuildContext context,
    String text, {
    String message = 'Copied',
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    AppFeedback.show(context, message);
  }
}
