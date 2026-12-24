import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/i18n/app_localizations.dart';
import '../../../../shared/widgets/winner_confetti_overlay.dart';
import '../../../../core/theme/widgets/glass_container.dart';
import '../../../../core/theme/widgets/animated_scale_button.dart';
import '../models/volleyball_models.dart';
import '../providers/volleyball_provider.dart';
import '../services/volleyball_pdf_service.dart';
import 'volleyball_signature_dialog.dart';
import 'volleyball_signals_screen.dart';
import '../../../../shared/widgets/shareable_scorecard.dart';
import '../../../../core/providers/audio_provider.dart';
import '../../../../core/providers/share_provider.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/multiplayer/widgets/multiplayer_client_overlay.dart';
import '../../../../core/models/session_model.dart';
import '../../../history/repository/session_repository.dart';

part 'volleyball_scoreboard_setup.dart';
part 'volleyball_scoreboard_layout.dart';
part 'volleyball_scoreboard_finished.dart';

class VolleyballScoreboard extends ConsumerStatefulWidget {
  const VolleyballScoreboard({super.key});

  @override
  ConsumerState<VolleyballScoreboard> createState() =>
      _VolleyballScoreboardState();
}

class _VolleyballScoreboardState extends ConsumerState<VolleyballScoreboard> {
  final _confettiController = WinnerConfettiController();
  bool _celebrationShown = false;

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _triggerCelebration(VolleyballGameState state, AppLocalizations l10n) {
    if (!state.matchFinished || _celebrationShown) return;
    _celebrationShown = true;

    final winnerName = state.setsWonA > state.setsWonB
        ? state.teamAName
        : state.teamBName;
    final (lpA, lpB) = state.leaguePoints;

    ref.read(audioServiceProvider).play(SfxType.fanfare);

    _confettiController.show(
      winnerName: winnerName,
      gameName: l10n.get('game_volleyball'),
      scores: [
        PlayerScore(state.teamAName, lpA),
        PlayerScore(state.teamBName, lpB),
      ],
      winnerColor: state.setsWonA > state.setsWonB
          ? Colors.blue.shade700
          : Colors.red.shade700,
      winnerEmoji: '🏐',
    );

    // Save session to history
    final session = Session(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startTime: DateTime.now(), // Estimate
      endTime: DateTime.now(),
      durationSeconds: 0,
      gameType: 'volleyball',
      players: [state.teamAName, state.teamBName],
      scores: {
        state.teamAName: lpA,
        state.teamBName: lpB,
      },
      gameData: {
        'setsWonA': state.setsWonA,
        'setsWonB': state.setsWonB,
        'type': state.type.name,
      },
      completed: true,
    );
    ref.read(sessionsProvider.notifier).addSession(session);

    // Auto-hide confetti after 4 seconds so _MatchFinishedView is accessible
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) _confettiController.hide();
    });
  }

  void _showContinueDialog(
    BuildContext context,
    VolleyballGameState state,
    AppLocalizations l10n,
  ) {
    final winnerName = state.setsWonA > state.setsWonB
        ? state.teamAName
        : state.teamBName;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.get('vb_continue_playing_title')),
        content: Text(
          l10n.getWith('vb_continue_playing_message', [winnerName]),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(volleyballStateProvider.notifier).confirmMatchFinished();
              Navigator.pop(context);
            },
            child: Text(l10n.get('cancel')),
          ),
          FilledButton(
            onPressed: () {
              _celebrationShown = false;
              ref
                  .read(volleyballStateProvider.notifier)
                  .continuePlayingRemainingSets();
              Navigator.pop(context);
            },
            child: Text(l10n.get('ok')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(volleyballStateProvider);
    final l10n = AppLocalizations.of(context);

    if (!state.setupDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const _SetupMatchDialog(),
        );
      });
    }

    if (state.matchFinished && !_celebrationShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _triggerCelebration(state, l10n);
      });
    }

    if (state.pendingContinue) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (state.pendingContinue) {
          _showContinueDialog(context, state, l10n);
        }
      });
    }

    // Use isTeamAOnLeft indirectly via teamASide in the children widgets

    return WinnerConfettiOverlay(
      controller: _confettiController,
      showButtons: false,
      child: MultiplayerClientOverlay(
        child: Stack(
          children: [
            Scaffold(
              appBar: AppBar(
                title: Text(l10n.get('game_volleyball')),
                leading: BackButton(onPressed: () => context.go('/games')),
                actions: [
                if (!state.matchFinished) ...[
                  IconButton(
                    icon: const Icon(Icons.undo),
                    onPressed: state.canUndo
                        ? () => ref.read(volleyballStateProvider.notifier).undo()
                        : null,
                    tooltip: l10n.get('game_undo'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: () => ref
                        .read(volleyballStateProvider.notifier)
                        .toggleSides(),
                    tooltip: l10n.get('vb_swap_sides'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_note),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) =>
                            const _SetupMatchDialog(isEditing: true),
                      );
                    },
                    tooltip: l10n.get('edit'),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.check_circle_outline,
                      color: Colors.green,
                    ),
                    onPressed: () => _confirmFinishEarly(context, ref, l10n),
                    tooltip: l10n.get('finishGame'),
                  ),
                ],
                IconButton(
                  icon: const Icon(Icons.rule),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const VolleyballSignalsScreen(),
                      ),
                    );
                  },
                  tooltip: l10n.get('vb_signals_title'),
                ),
                IconButton(
                  icon: const Icon(Icons.help_outline),
                  onPressed: () {
                    launchUrl(
                      Uri.parse(
                        'https://faserf.github.io/NexScore/docs/user_guide/games/#volleyball-scoreboard',
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                  tooltip: l10n.get('nav_help'),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => _confirmResetDialog(context, ref, l10n),
                  tooltip: l10n.get('game_reset'),
                ),
              ],
            ),
            body: state.matchFinished && !state.pendingContinue
                ? _MatchFinishedView(state: state)
                : _ScoreboardBody(state: state),
          ),
          if (state.pendingSideSwitch)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.8),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.swap_horiz,
                        size: 100,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.get('vb_side_switch_title'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.get('vb_side_switch_subtitle'),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 48),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 48,
                            vertical: 20,
                          ),
                        ),
                        onPressed: () => ref
                            .read(volleyballStateProvider.notifier)
                            .confirmSideSwitch(),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.get('ok').toUpperCase()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

  void _confirmResetDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.get('game_reset')),
        content: Text(l10n.get('game_reset_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.get('cancel')),
          ),
          TextButton(
            onPressed: () {
              _celebrationShown = false;
              ref.read(volleyballStateProvider.notifier).resetGame();
              Navigator.pop(context);
            },
            child: Text(
              l10n.get('ok'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmFinishEarly(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.get('wizard_end_game')),
        content: Text(l10n.get('wizard_end_game_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.get('cancel')),
          ),
          TextButton(
            onPressed: () {
              ref.read(volleyballStateProvider.notifier).finishMatchEarly();
              Navigator.pop(context);
            },
            child: Text(
              l10n.get('ok'),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

