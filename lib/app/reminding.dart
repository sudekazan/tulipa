import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'services.dart';

/// Plans the coming week's reminders in the language of the app.
Future<void> scheduleReminders(BuildContext context) {
  final services = Services.of(context);
  final l10n = AppLocalizations.of(context);
  final progress = services.progress;
  return services.reminders.schedule((
    title: progress.isDailyOpen ? l10n.reminderTitle : l10n.reminderTitleEarly,
    body: l10n.reminderBody,
    channel: l10n.reminderChannel,
  ), skipToday: progress.isDailyDone(services.clock()));
}

/// Asks the phone for permission and switches the reminder on.
/// False when notifications are not allowed.
Future<bool> enableReminder(BuildContext context) async {
  final services = Services.of(context);
  if (!await services.reminders.askPermission()) return false;
  services.settings.reminder = true;
  if (context.mounted) await scheduleReminders(context);
  return true;
}
