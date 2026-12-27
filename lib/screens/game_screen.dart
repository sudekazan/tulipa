import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app/backdrop.dart';
import '../app/game_controller.dart';
import '../app/level_goal.dart';
import '../app/reminding.dart';
import '../app/services.dart';
import '../app/settings.dart';
import '../app/theme.dart';
import '../game/game_state.dart';
import '../game/level_spec.dart';
import '../l10n/app_localizations.dart';
import '../services/ads.dart';
import '../services/feedback.dart';
import '../widgets/celebration.dart';
import '../widgets/common.dart';
import '../widgets/game_board.dart';
import '../widgets/goal_view.dart';

enum _Phase {
  playing,

  /// The level is won. The way on appears after the party and maybe an ad.
  celebrating,
  won,
  lost,
}

/// Plays the current level, or the daily puzzle when [day] is given.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.day});

  final DateTime? day;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final Services _services = Services.of(context);
  late GameController _game;

  _Phase _phase = _Phase.playing;

  /// An ad is on its way, so buttons do nothing.
  bool _busy = false;

  String? _message;
  Timer? _messageTimer;

  @override
  void initState() {
    super.initState();
    _game = _newGame();
    _begin();
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _game.dispose();
    super.dispose();
  }

  GameController _newGame() => switch (widget.day) {
    final day? => GameController.daily(_services.progress, day),
    null => GameController.level(
      _services.progress,
      _services.levels,
      _services.progress.level,
    ),
  };

  Map<String, Object> get _eventDetails => {
    if (_game.level case final level?) 'level': level else 'daily': true,
  };

  bool get _isHard => switch (_game.level) {
    final level? => isHardLevel(level),
    null => false,
  };

  void _begin() {
    final isFresh =
        _game.state.board.length == _game.tiles.length &&
        _game.state.undosLeft == GameState.maxUndos;
    if (isFresh) _services.analytics.log('level_start', _eventDetails);
    _phase = _game.state.status == GameStatus.lost
        ? _Phase.lost
        : _Phase.playing;

    // The very first level stays free of questions and ads.
    if (_game.level == 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final motifs = motifsUnlockedAt(_game.level ?? 0);
      if (isFresh && motifs.isNotEmpty) {
        await showNewMotifs(
          context,
          motifs,
          title: AppLocalizations.of(context).newMotif,
        );
      }
      await _services.ads.start();
    });
  }

  Future<void> _pick(int tileId) async {
    if (_busy || _phase != _Phase.playing) return;
    _services.feedback.play(GameEvent.tile);
    _game.pick(tileId);
    switch (_game.state.status) {
      case GameStatus.playing:
        break;
      case GameStatus.lost:
        _services.analytics.log('level_lose', _eventDetails);
        await _lose();
      case GameStatus.won:
        _services.analytics.log('level_win', _eventDetails);
        await _win();
    }
  }

  Future<void> _lose() async {
    final game = _game;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted || game != _game || game.state.status != GameStatus.lost) {
      return;
    }
    _services.feedback.play(GameEvent.lose);
    setState(() => _phase = _Phase.lost);
  }

  Future<void> _win() async {
    await Future<void>.delayed(GameBoard.clearTime);
    if (!mounted) return;
    _services.feedback.play(GameEvent.win);
    setState(() => _phase = _Phase.celebrating);
    // The short party also keeps fast fingers from tapping into the ad.
    await Future<void>.delayed(Celebration.duration);
    if (!mounted) return;
    final level = _game.level;
    // The question for a rating takes the place of an ad, never follows one.
    final asksReview = level != null && _services.progress.mayAskReview(level);
    if (level != null && !asksReview) {
      final wasShown = await _services.ads.showInterstitialAfter(level);
      if (wasShown) _services.analytics.log('ad_interstitial', _eventDetails);
      if (!mounted) return;
    }
    setState(() => _phase = _Phase.won);
    if (asksReview) {
      _services.progress.markReview();
      await _services.reviews.ask();
    }
  }

  Future<void> _nextLevel() async {
    if (_game.level == 1) {
      await showNewMotifs(
        context,
        motifsUnlockedAt(1),
        title: AppLocalizations.of(context).firstMotifs,
      );
      if (!mounted) return;
    }
    final old = _game;
    setState(() {
      _game = _newGame();
      _begin();
    });
    // The board still listens until it has been rebuilt.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _restart() {
    _services.analytics.log('level_restart', _eventDetails);
    _game.restart();
    setState(() => _phase = _Phase.playing);
  }

  /// Shows a rewarded ad and gives the [reward] only when it was earned.
  Future<void> _forAd(String name, VoidCallback reward) async {
    if (_busy) return;
    setState(() => _busy = true);
    final earned = await _services.ads.showRewarded();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!earned) return;
    _services.analytics.log('ad_reward', {'for': name});
    reward();
  }

  void _hint() {
    final l10n = AppLocalizations.of(context);
    switch (_game.checkHint()) {
      case HintCheck.available when _services.progress.hasFreeHint:
        _services.progress.useFreeHint();
        _game.showHint();
      case HintCheck.available:
        _forAd('hint', _game.showHint);
      case HintCheck.shuffleInstead:
        _tell(l10n.hintShuffleInstead);
      case HintCheck.stuck:
        _tell(l10n.hintStuck);
    }
  }

  /// Says once why a dark tile does not move. After that it only shakes.
  void _explainCovered() {
    if (_services.progress.coveredTipShown) return;
    _services.progress.markCoveredTip();
    _tell(AppLocalizations.of(context).coveredTip);
  }

  /// Leaves a finished daily puzzle. After the first one the player is asked,
  /// once, whether to be reminded tomorrow.
  Future<void> _leaveDaily() async {
    final progress = _services.progress;
    if (!progress.reminderOffered && !_services.settings.reminder) {
      progress.markReminderOffer();
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => const _ReminderOffer(),
      );
      if (!mounted) return;
      if (yes ?? false) await enableReminder(context);
    }
    if (mounted) Navigator.pop(context);
  }

  void _shuffle() {
    if (_game.canShuffleBoard) {
      _forAd('shuffle', () {
        _services.feedback.play(GameEvent.shuffle);
        _game.shuffle();
      });
    } else {
      _tell(AppLocalizations.of(context).shuffleUseless);
    }
  }

  void _continue() => _forAd('continue', () {
    _game.continueGame();
    setState(() => _phase = _Phase.playing);
  });

  /// Shows a short message at the top, away from the buttons.
  void _tell(String message) {
    _messageTimer?.cancel();
    _messageTimer = Timer(
      const Duration(seconds: 4),
      () => setState(() => _message = null),
    );
    setState(() => _message = message);
  }

  Future<void> _pause() async {
    final choice = await showDialog<_PauseChoice>(
      context: context,
      builder: (context) => _PauseMenu(_services.settings),
    );
    if (!mounted) return;
    switch (choice) {
      case _PauseChoice.restart:
        await _askRestart();
      case _PauseChoice.home:
        Navigator.pop(context);
      case null:
        break;
    }
  }

  /// Starts over, but asks first when there are moves to lose.
  Future<void> _askRestart() async {
    if (_game.state.board.length < _game.tiles.length) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => const _RestartQuestion(),
      );
      if (!mounted || !(yes ?? false)) return;
    }
    _restart();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: PatternBackground(
        backdrop: switch (_game.level) {
          final level? => Backdrop.forLevel(level),
          null => Backdrop.blue,
        },
        child: Stack(
          children: [
            SafeArea(
              minimum: const EdgeInsets.only(bottom: 12),
              child: Column(
                children: [
                  _header(context),
                  if (_game.level == 1) _Lesson(_game),
                  Expanded(
                    child: GameBoard(
                      controller: _game,
                      onPick: _pick,
                      onCoveredTap: _explainCovered,
                      onMatchLanded: () =>
                          _services.feedback.play(GameEvent.match),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ListenableBuilder(
                    listenable: Listenable.merge([_game, _services.ads]),
                    builder: (context, _) => _helpers(context),
                  ),
                ],
              ),
            ),
            if (_message case final message?) _Message(message),
            if (_phase != _Phase.playing)
              Positioned.fill(child: _result(context)),
          ],
        ),
      ),
    ),
  );

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: 56),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 10,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      switch (_game.level) {
                        final level? => l10n.level(level),
                        null => l10n.dailyPuzzle,
                      },
                      style: AppText.title.copyWith(
                        fontSize: 23,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (_isHard) const _HardLabel(),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: IconButton(
              onPressed: _phase == _Phase.playing ? _pause : null,
              tooltip: l10n.pause,
              iconSize: 30,
              color: Colors.white,
              icon: const Icon(Icons.pause_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _helpers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final playing = _phase == _Phase.playing && !_busy;
    final hasAd = _services.ads.rewardedStatus == RewardedStatus.ready;
    final canPlay = playing && _game.state.status == GameStatus.playing;
    final adText = _adText(l10n, l10n.watchAd);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: GameButton(
              label: l10n.undo,
              detail: _undoText(l10n),
              onPressed: playing && _game.state.canUndo ? _game.undo : null,
            ),
          ),
          // The first level has no ads, so it shows no buttons for them.
          if (_game.level != 1) ...[
            Expanded(
              child: _services.progress.hasFreeHint
                  ? GameButton(
                      label: l10n.hint,
                      detail: l10n.free,
                      onPressed: canPlay ? _hint : null,
                    )
                  : GameButton.reward(
                      label: l10n.hint,
                      detail: adText,
                      showsPlayIcon: hasAd,
                      onPressed: canPlay && hasAd ? _hint : null,
                    ),
            ),
            Expanded(
              child: GameButton.reward(
                label: l10n.shuffle,
                detail: adText,
                showsPlayIcon: hasAd,
                onPressed: canPlay && hasAd ? _shuffle : null,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Whether the last move that cannot be undone cleared a match, rather than
  /// set tiles aside after the tray was full.
  bool get _justMatched {
    final GameState(:board, :tray, :hold) = _game.state;
    final justContinued =
        hold.length == GameState.continueSize &&
        tray.length == GameState.trayCapacity - GameState.continueSize;
    final left = board.length + tray.length + hold.length;
    return left < _game.tiles.length && !justContinued;
  }

  /// How many undos are left, or why the button does not work now.
  String _undoText(AppLocalizations l10n) => switch (_game.state) {
    GameState(undosLeft: 0) => l10n.noUndosLeft,
    GameState(canUndo: false) when _justMatched => l10n.undoNotAfterMatch,
    GameState(canUndo: false) => l10n.undoNeedsTile,
    GameState(:final undosLeft) => l10n.undosLeft(undosLeft),
  };

  /// [whenReady], or why there is no ad to watch now.
  String _adText(AppLocalizations l10n, String whenReady) =>
      switch (_services.ads.rewardedStatus) {
        RewardedStatus.ready => whenReady,
        RewardedStatus.loading => l10n.adLoading,
        RewardedStatus.offline => l10n.needsInternet,
        RewardedStatus.unavailable => l10n.noAdNow,
      };

  Widget _result(BuildContext context) => ColoredBox(
    color: const Color(0xA60A2A38),
    child: Stack(
      children: [
        if (_phase != _Phase.lost)
          Positioned.fill(
            child: Celebration(key: const ValueKey('party'), isGrand: _isHard),
          ),
        SafeArea(
          child: GameCard(
            children: _phase == _Phase.lost ? _lost(context) : _won(context),
          ),
        ),
      ],
    ),
  );

  List<Widget> _won(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final level = _game.level;
    return [
      CardTitle(_isHard ? l10n.wonHard : l10n.won),
      const SizedBox(height: 8),
      CardText(level == null ? l10n.dailyWon : l10n.levelDone(level)),
      if (widget.day case final day?) ...[
        const SizedBox(height: 4),
        CardText(l10n.dailyStreak(_services.progress.dailyStreak(day))),
      ],
      if (level != null) ...[
        const SizedBox(height: 16),
        GoalView(LevelGoal.afterWinning(level), justWon: true),
      ],
      // The card grows when the way on appears, so it never looks half empty.
      AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: _phase != _Phase.won
            ? const SizedBox(width: double.infinity)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  if (level == null)
                    GameButton.primary(label: l10n.home, onPressed: _leaveDaily)
                  else ...[
                    GameButton.primary(
                      label: l10n.nextLevel,
                      onPressed: _nextLevel,
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.inkSoft,
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(l10n.home),
                    ),
                  ],
                ],
              ),
      ),
    ];
  }

  List<Widget> _lost(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canContinue = _game.state.canContinue && _game.level != 1;
    return [
      CardTitle(l10n.lost),
      const SizedBox(height: 8),
      CardText(canContinue ? l10n.lostInfo : l10n.lostNoContinue),
      const SizedBox(height: 20),
      if (canContinue) ...[
        ListenableBuilder(
          listenable: _services.ads,
          builder: (context, _) => GameButton.reward(
            label: l10n.continueGame,
            detail: _adText(l10n, l10n.continueReward),
            showsPlayIcon: _services.ads.rewardedStatus == RewardedStatus.ready,
            fontSize: 19,
            onPressed:
                !_busy && _services.ads.rewardedStatus == RewardedStatus.ready
                ? _continue
                : null,
          ),
        ),
        const SizedBox(height: 10),
      ],
      GameButton.primary(
        label: l10n.restart,
        onPressed: _busy ? null : _restart,
      ),
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.inkSoft,
          minimumSize: const Size(48, 48),
        ),
        child: Text(l10n.home),
      ),
    ];
  }
}

/// Tells next to the title that this level is harder than the others.
class _HardLabel extends StatelessWidget {
  const _HardLabel();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: AppColors.reward,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      AppLocalizations.of(context).hardLevel,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    ),
  );
}

/// Three short sentences that teach the game while the first level is played.
class _Lesson extends StatelessWidget {
  const _Lesson(this.game);

  final GameController game;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        final text = switch (game.lessonStep) {
          0 => l10n.lessonTap,
          1 => l10n.lessonMatch,
          2 => l10n.lessonFull,
          _ => null,
        };
        // The room is kept, so the board does not jump when the text goes.
        return SizedBox(
          height: 64,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: text == null
                ? const SizedBox.expand()
                : Center(
                    key: ValueKey(text),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.tileFace,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            text,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _ReminderOffer extends StatelessWidget {
  const _ReminderOffer();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameCard(
      children: [
        CardTitle(l10n.reminderOffer),
        const SizedBox(height: 8),
        CardText(l10n.reminderInfo),
        const SizedBox(height: 20),
        GameButton.primary(
          label: l10n.reminderYes,
          onPressed: () => Navigator.pop(context, true),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.inkSoft,
            minimumSize: const Size(48, 48),
          ),
          child: Text(l10n.reminderNo),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: IgnorePointer(
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 56, 20, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.tileFace,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x55000000), blurRadius: 14),
            ],
          ),
          child: Semantics(
            liveRegion: true,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: AppColors.ink),
            ),
          ),
        ),
      ),
    ),
  );
}

enum _PauseChoice { restart, home }

class _PauseMenu extends StatelessWidget {
  const _PauseMenu(this.settings);

  final Settings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameCard(
      children: [
        CardTitle(l10n.paused),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: settings,
          builder: (context, _) => Column(
            children: [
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
            ],
          ),
        ),
        const SizedBox(height: 14),
        GameButton.primary(
          label: l10n.resume,
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(height: 10),
        GameButton(
          label: l10n.restart,
          color: AppColors.tileEdge,
          onPressed: () => Navigator.pop(context, _PauseChoice.restart),
        ),
        const SizedBox(height: 10),
        GameButton(
          label: l10n.home,
          color: AppColors.tileEdge,
          onPressed: () => Navigator.pop(context, _PauseChoice.home),
        ),
      ],
    );
  }
}

class _RestartQuestion extends StatelessWidget {
  const _RestartQuestion();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GameCard(
      children: [
        CardTitle(l10n.restartQuestion),
        const SizedBox(height: 8),
        CardText(l10n.restartInfo),
        const SizedBox(height: 20),
        GameButton.primary(
          label: l10n.restart,
          onPressed: () => Navigator.pop(context, true),
        ),
        const SizedBox(height: 10),
        GameButton(
          label: l10n.restartCancel,
          color: AppColors.tileEdge,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
