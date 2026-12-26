import 'package:material_ui/material_ui.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import 'privacy_screen.dart';

/// Plans the daily reminders in the current language.
Future<void> scheduleReminders(BuildContext context) {
  final services = Services.of(context);
  final l10n = AppLocalizations.of(context);
  return services.reminders.schedule((
    title: l10n.reminderTitle,
    body: l10n.reminderBody,
    channel: l10n.reminderChannel,
  ), skipToday: services.progress.isDailyDone(services.clock()));
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _tell(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _setReminder(BuildContext context, bool on) async {
    final services = Services.of(context);
    if (!on) {
      services.settings.reminder = false;
      await services.reminders.cancel();
      return;
    }
    final allowed = await services.reminders.askPermission();
    if (!context.mounted) return;
    if (!allowed) {
      _tell(context, AppLocalizations.of(context).reminderBlocked);
      return;
    }
    services.settings.reminder = true;
    await scheduleReminders(context);
  }

  Future<void> _changeAdConsent(BuildContext context) async {
    final changed = await Services.of(context).ads.showPrivacyOptions();
    if (changed || !context.mounted) return;
    _tell(context, AppLocalizations.of(context).adChoicesNotNeeded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = Services.of(context).settings;
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(l10n.settings),
              Expanded(
                child: ListenableBuilder(
                  listenable: settings,
                  builder: (context, _) => ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _Group([
                        _Switch(
                          l10n.music,
                          value: settings.music,
                          onChanged: (on) => settings.music = on,
                        ),
                        _Switch(
                          l10n.sound,
                          value: settings.sound,
                          onChanged: (on) => settings.sound = on,
                        ),
                        _Switch(
                          l10n.vibration,
                          value: settings.vibration,
                          onChanged: (on) => settings.vibration = on,
                        ),
                        _Switch(
                          l10n.reminder,
                          info: l10n.reminderInfo,
                          value: settings.reminder,
                          onChanged: (on) => _setReminder(context, on),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      _Group([
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.language,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: _LanguageMenu(
                                  value: settings.languageCode,
                                  onChanged: (code) =>
                                      settings.languageCode = code,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      _Group([
                        ListTile(
                          title: Text(l10n.privacyPolicy),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const PrivacyScreen(),
                            ),
                          ),
                        ),
                        ListTile(
                          title: Text(l10n.adChoices),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _changeAdConsent(context),
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.tileFace,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _Switch extends StatelessWidget {
  const _Switch(
    this.label, {
    this.info,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? info;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    title: Text(label),
    subtitle: info == null ? null : Text(info!),
    value: value,
    activeTrackColor: AppColors.background,
    onChanged: onChanged,
  );
}

class _LanguageMenu extends StatelessWidget {
  const _LanguageMenu({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<String?>(
    value: value,
    isExpanded: true,
    underline: const SizedBox(),
    dropdownColor: AppColors.tileFace,
    borderRadius: BorderRadius.circular(14),
    onChanged: onChanged,
    items: [
      DropdownMenuItem(
        value: null,
        child: Text(AppLocalizations.of(context).languageSystem),
      ),
      // A language is always listed by its own name.
      const DropdownMenuItem(value: 'en', child: Text('English')),
      const DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
    ],
  );
}
