import 'package:flutter/widgets.dart';

import '../game/level_pack.dart';
import '../services/ads.dart';
import '../services/analytics.dart';
import '../services/feedback.dart';
import '../services/reminders.dart';
import '../services/reviews.dart';
import '../services/support.dart';
import 'progress.dart';
import 'settings.dart';

/// Everything the screens share. Get it with `Services.of(context)`.
class Services extends InheritedWidget {
  const Services({
    super.key,
    required this.progress,
    required this.settings,
    required this.levels,
    required this.ads,
    required this.feedback,
    required this.reminders,
    required this.analytics,
    required this.reviews,
    required this.support,
    this.clock = DateTime.now,
    required super.child,
  });

  final Progress progress;
  final Settings settings;
  final LevelPack levels;
  final Ads ads;
  final GameFeedback feedback;
  final Reminders reminders;
  final Analytics analytics;
  final Reviews reviews;
  final Support support;
  final DateTime Function() clock;

  static Services of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Services>()!;

  @override
  bool updateShouldNotify(Services oldWidget) => false;
}
