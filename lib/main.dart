import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/progress.dart';
import 'app/services.dart';
import 'app/settings.dart';
import 'app/store.dart';
import 'game/level_pack.dart';
import 'services/ad_policy.dart';
import 'services/analytics.dart';
import 'services/feedback.dart';
import 'services/google_ads.dart';
import 'services/reminders.dart';
import 'services/reviews.dart';
import 'services/support.dart';

/// Given to the store build: `--dart-define=APTABASE_KEY=...`
const _aptabaseKey = String.fromEnvironment('APTABASE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _addFontLicenses();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  final (store, levels) = await (
    Store.open(),
    rootBundle.loadString('assets/levels/levels.json').then(LevelPack.decode),
  ).wait;
  final settings = Settings(store);
  final feedback = DeviceFeedback(settings);
  unawaited(feedback.start());

  runApp(
    Services(
      progress: Progress(store),
      settings: settings,
      levels: levels,
      ads: GoogleAds(AdPolicy(store), onAdVisible: feedback.setAdVisible),
      feedback: feedback,
      reminders: DeviceReminders(),
      analytics: Analytics.forKey(_aptabaseKey),
      reviews: const StoreReviews(),
      support: const WebSupport(),
      child: const TulipaApp(),
    ),
  );
}

void _addFontLicenses() => LicenseRegistry.addLicense(() async* {
  for (final font in ['Lora', 'Poppins']) {
    yield LicenseEntryWithLineBreaks([
      font,
    ], await rootBundle.loadString('assets/fonts/OFL-$font.txt'));
  }
});
