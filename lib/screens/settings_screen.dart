import 'package:material_ui/material_ui.dart';

import '../app/reminding.dart';
import '../app/services.dart';
import '../app/theme.dart';
import '../app/version.dart';
import '../l10n/app_localizations.dart';
import '../services/support.dart';
import '../widgets/common.dart';
import 'privacy_screen.dart';

/// Shows a level picker, for trying levels out:
/// `flutter run --release --dart-define=LEVEL_PICKER=true`
const _hasLevelPicker = bool.fromEnvironment('LEVEL_PICKER');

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
    final allowed = await enableReminder(context);
    if (allowed || !context.mounted) return;
    _tell(context, AppLocalizations.of(context).reminderBlocked);
  }

  Future<void> _changeAdConsent(BuildContext context) async {
    final changed = await Services.of(context).ads.showPrivacyOptions();
    if (changed || !context.mounted) return;
    _tell(context, AppLocalizations.of(context).adChoicesNotNeeded);
  }

  Future<void> _openSupport(BuildContext context) async {
    final opened = await Services.of(context).support.open();
    if (opened || !context.mounted) return;
    _tell(context, AppLocalizations.of(context).supportNotOpened(Support.host));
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
                        SettingSwitch(
                          l10n.music,
                          value: settings.music,
                          onChanged: (on) => settings.music = on,
                        ),
                        SettingSwitch(
                          l10n.sound,
                          value: settings.sound,
                          onChanged: (on) => settings.sound = on,
                        ),
                        SettingSwitch(
                          l10n.vibration,
                          value: settings.vibration,
                          onChanged: (on) => settings.vibration = on,
                        ),
                        SettingSwitch(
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
                          title: Text(l10n.support),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _openSupport(context),
                        ),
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
                      const SizedBox(height: 16),
                      Text(
                        l10n.version(appVersion),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      if (_hasLevelPicker) const _LevelPicker(),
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

/// Never part of the released app, so its text is not translated.
class _LevelPicker extends StatefulWidget {
  const _LevelPicker();

  @override
  State<_LevelPicker> createState() => _LevelPickerState();
}

class _LevelPickerState extends State<_LevelPicker> {
  final _number = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _go() {
    final level = int.tryParse(_number.text) ?? 0;
    if (level < 1) return;
    Services.of(context).progress.jumpTo(level);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: _Group([
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 8),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: TextField(
                controller: _number,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Bölüme git (yalnızca deneme)',
                ),
              ),
            ),
            // The number keyboard of the iPhone has no key to finish with.
            FilledButton(onPressed: _go, child: const Text('Git')),
          ],
        ),
      ),
    ]),
  );
}
