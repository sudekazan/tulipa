import 'package:material_ui/material_ui.dart';

import '../app/services.dart';
import '../app/theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import 'collection_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Services _services = Services.of(context);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The date can change while the app sleeps.
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Shows today's state and plans the reminders of the coming week.
  void _refresh() {
    if (!mounted) return;
    setState(() {});
    if (_services.settings.reminder) scheduleReminders(context);
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = _services.progress;
    final today = _services.clock();
    final isDailyDone = progress.isDailyDone(today);
    final streak = progress.dailyStreak(today);
    return Scaffold(
      body: PatternBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                    maxWidth: 400,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 24),
                      const _Logo(),
                      const SizedBox(height: 44),
                      GameButton.primary(
                        label: l10n.play,
                        detail: l10n.level(progress.level),
                        fontSize: 26,
                        onPressed: () => _open(const GameScreen()),
                      ),
                      const SizedBox(height: 14),
                      _DailyCard(
                        title: l10n.dailyPuzzle,
                        detail: isDailyDone ? l10n.dailyDone : l10n.dailyReady,
                        streak: streak > 0 ? l10n.dailyStreak(streak) : null,
                        isDone: isDailyDone,
                        onTap: isDailyDone
                            ? null
                            : () => _open(GameScreen(day: today)),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        spacing: 14,
                        children: [
                          Expanded(
                            child: GameButton(
                              label: l10n.collection,
                              fontSize: 16,
                              color: AppColors.tray,
                              textColor: Colors.white,
                              onPressed: () => _open(const CollectionScreen()),
                            ),
                          ),
                          Expanded(
                            child: GameButton(
                              label: l10n.settings,
                              fontSize: 16,
                              color: AppColors.tray,
                              textColor: Colors.white,
                              onPressed: () => _open(const SettingsScreen()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppColors.tileFace,
      borderRadius: BorderRadius.circular(26),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset(
              'assets/images/icon.png',
              width: 96,
              height: 96,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 18),
          Semantics(
            header: true,
            child: Text(
              AppLocalizations.of(context).appTitle,
              style: AppText.title.copyWith(
                fontSize: 54,
                color: AppColors.brand,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    ),
  );
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({
    required this.title,
    required this.detail,
    required this.streak,
    required this.isDone,
    required this.onTap,
  });

  final String title;
  final String detail;
  final String? streak;
  final bool isDone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.tileFace,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  if (streak case final streak?)
                    Text(
                      streak,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brand,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              isDone
                  ? Icons.check_circle_rounded
                  : Icons.calendar_today_rounded,
              color: isDone ? const Color(0xFF2B8757) : AppColors.background,
              size: 28,
            ),
          ],
        ),
      ),
    ),
  );
}
