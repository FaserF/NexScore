part of 'volleyball_scoreboard.dart';

class _PortraitScoreboard extends ConsumerWidget {
  final VolleyballGameState state;
  final AppLocalizations l10n;
  const _PortraitScoreboard({required this.state, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTeamAFirst = state.teamASide == VolleyballSide.left;
    final team1Id = isTeamAFirst ? 'A' : 'B';
    final team2Id = isTeamAFirst ? 'B' : 'A';

    return Column(
      children: [
        _SetSummary(state: state, l10n: l10n),
        Expanded(
          child: Column(
            children: [
              _TeamScoreArea(
                teamId: team1Id,
                name: team1Id == 'A' ? state.teamAName : state.teamBName,
                score: team1Id == 'A'
                    ? state.currentSet.scoreA
                    : state.currentSet.scoreB,
                isServing: state.server == team1Id,
                color: team1Id == 'A'
                    ? Colors.blue.shade700
                    : Colors.red.shade700,
                timeouts: team1Id == 'A'
                    ? state.currentSet.timeoutsTakenA
                    : state.currentSet.timeoutsTakenB,
                maxTimeouts: state.rules.timeoutsPerSet,
              ),
              const Divider(height: 1, thickness: 2),
              _TeamScoreArea(
                teamId: team2Id,
                name: team2Id == 'A' ? state.teamAName : state.teamBName,
                score: team2Id == 'A'
                    ? state.currentSet.scoreA
                    : state.currentSet.scoreB,
                isServing: state.server == team2Id,
                color: team2Id == 'A'
                    ? Colors.blue.shade700
                    : Colors.red.shade700,
                timeouts: team2Id == 'A'
                    ? state.currentSet.timeoutsTakenA
                    : state.currentSet.timeoutsTakenB,
                maxTimeouts: state.rules.timeoutsPerSet,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LandscapeScoreboard extends ConsumerWidget {
  final VolleyballGameState state;
  final AppLocalizations l10n;
  const _LandscapeScoreboard({required this.state, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTeamAFirst = state.teamASide == VolleyballSide.left;
    final team1Id = isTeamAFirst ? 'A' : 'B';
    final team2Id = isTeamAFirst ? 'B' : 'A';

    return Column(
      children: [
        _SetSummary(state: state, l10n: l10n),
        Expanded(
          child: Row(
            children: [
              _TeamScoreArea(
                teamId: team1Id,
                name: team1Id == 'A' ? state.teamAName : state.teamBName,
                score: team1Id == 'A'
                    ? state.currentSet.scoreA
                    : state.currentSet.scoreB,
                isServing: state.server == team1Id,
                color: team1Id == 'A'
                    ? Colors.blue.shade700
                    : Colors.red.shade700,
                timeouts: team1Id == 'A'
                    ? state.currentSet.timeoutsTakenA
                    : state.currentSet.timeoutsTakenB,
                maxTimeouts: state.rules.timeoutsPerSet,
              ),
              const VerticalDivider(width: 1, thickness: 2),
              _TeamScoreArea(
                teamId: team2Id,
                name: team2Id == 'A' ? state.teamAName : state.teamBName,
                score: team2Id == 'A'
                    ? state.currentSet.scoreA
                    : state.currentSet.scoreB,
                isServing: state.server == team2Id,
                color: team2Id == 'A'
                    ? Colors.blue.shade700
                    : Colors.red.shade700,
                timeouts: team2Id == 'A'
                    ? state.currentSet.timeoutsTakenA
                    : state.currentSet.timeoutsTakenB,
                maxTimeouts: state.rules.timeoutsPerSet,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SetSummary extends StatelessWidget {
  final VolleyballGameState state;
  final AppLocalizations l10n;
  const _SetSummary({required this.state, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      borderRadius: 12,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SetWinsIndicator(count: state.setsWonA, color: Colors.blue),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Text(
                  'SET ${state.currentSetIndex + 1}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  l10n.get('vb_sets'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _SetWinsIndicator(count: state.setsWonB, color: Colors.red),
        ],
      ),
    );
  }
}

class _SetWinsIndicator extends StatelessWidget {
  final int count;
  final Color color;
  const _SetWinsIndicator({required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(3, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: index < count ? color : color.withValues(alpha: 0.2),
            border: Border.all(color: color, width: 1),
          ),
        );
      }),
    );
  }
}

class _TeamScoreArea extends ConsumerWidget {
  final String teamId;
  final String name;
  final int score;
  final bool isServing;
  final Color color;
  final int timeouts;
  final int maxTimeouts;

  const _TeamScoreArea({
    required this.teamId,
    required this.name,
    required this.score,
    required this.isServing,
    required this.color,
    required this.timeouts,
    required this.maxTimeouts,
  });

  Future<void> _showInitialServerDialog(
    BuildContext context,
    WidgetRef ref,
    VolleyballGameState state,
    AppLocalizations l10n,
    String scorerTeamId,
  ) async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(l10n.get('vb_select_initial_server')),
        content: Text(l10n.get('vb_select_initial_server_desc')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'A'),
            child: Text(state.teamAName),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'B'),
            child: Text(state.teamBName),
          ),
        ],
      ),
    );

    if (result != null) {
      ref.read(volleyballStateProvider.notifier).setServer(result);
      // After setting the initial server, add the point
      ref.read(volleyballStateProvider.notifier).addPoint(scorerTeamId);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(volleyballStateProvider);

    return Expanded(
      child: InkWell(
        onTap: () {
          if (state.server == null) {
            _showInitialServerDialog(context, ref, state, l10n, teamId);
          } else {
            ref.read(volleyballStateProvider.notifier).addPoint(teamId);
          }
        },
        onLongPress: () =>
            ref.read(volleyballStateProvider.notifier).removePoint(teamId),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.15),
                color.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      name.toUpperCase(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: color,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Text(
                        '$score',
                        key: ValueKey(score),
                        style: TextStyle(
                          fontSize: 140,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          fontFamily: 'monospace',
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isServing)
                Positioned(
                  top: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orange.withValues(alpha: 0.4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.sports_volleyball,
                            size: 16,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.get('vb_serving'),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Text(
                      '${l10n.get('vb_timeouts')}: $timeouts / $maxTimeouts',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: timeouts >= maxTimeouts 
                            ? Colors.grey 
                            : color.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(maxTimeouts, (index) {
                        final taken = index < timeouts;
                        return AnimatedScaleButton(
                          onPressed: taken || state.currentSet.isFinished
                              ? () {}
                              : () => ref
                                    .read(volleyballStateProvider.notifier)
                                    .takeTimeout(teamId),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 50,
                            height: 8,
                            decoration: BoxDecoration(
                              color: taken
                                  ? Colors.grey.withValues(alpha: 0.3)
                                  : color,
                              borderRadius: BorderRadius.circular(4),
                              border: taken 
                                  ? null 
                                  : Border.all(color: Colors.white24, width: 0.5),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

