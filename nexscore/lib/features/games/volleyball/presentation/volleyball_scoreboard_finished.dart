part of 'volleyball_scoreboard.dart';

class _MatchFinishedView extends ConsumerWidget {
  final VolleyballGameState state;
  const _MatchFinishedView({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final winner = state.setsWonA > state.setsWonB
        ? state.teamAName
        : state.teamBName;
    final (lpA, lpB) = state.leaguePoints;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            const Icon(Icons.emoji_events, size: 80, color: Colors.amber),
            const SizedBox(height: 16),
            Text(
              l10n.get('vb_match_finished'),
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.getWith('vb_winner', [winner]),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(color: Colors.amber.shade900),
            ),
            const SizedBox(height: 24),
            GlassContainer(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _FinishedTeamScore(
                        name: state.teamAName,
                        sets: state.setsWonA,
                        color: Colors.blue,
                      ),
                      const Text(
                        ':',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _FinishedTeamScore(
                        name: state.teamBName,
                        sets: state.setsWonB,
                        color: Colors.red,
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(
                    l10n.get('vb_league_points').toUpperCase(),
                    style: TextStyle(
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$lpA - $lpB',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.orange,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (state.ruleSet == VolleyballRuleSet.bvv)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        l10n.get('vb_rule_bvv'),
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Set summaries with timestamps
            ...List.generate(state.sets.length, (index) {
              final s = state.sets[index];
              if (!s.isFinished && s.scoreA == 0 && s.scoreB == 0) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      l10n.getWith('vb_set_with_number', [(index + 1).toString()]),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      '${s.scoreA} - ${s.scoreB}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (s.startedAt != null || s.endedAt != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        _formatTimeRange(s.startedAt, s.endedAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
            const SizedBox(height: 32),
            // Action buttons — directly in the finished view (no overlap)
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: () => _showExportFlow(context, ref),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: Text(l10n.get('vb_export_pdf')),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => context.go('/games'),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.get('nav_games')), // Using 'nav_games' or similar to go back to overview
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ref
                        .read(shareServiceProvider)
                        .shareWidget(
                          context,
                          ShareableScorecard(
                            gameName: l10n.get('game_volleyball'),
                            winnerName: winner,
                            winnerEmoji: '🏐',
                            winnerColor: state.setsWonA > state.setsWonB
                                ? Colors.blue.shade700
                                : Colors.red.shade700,
                            finalScores: [
                              PlayerScore(state.teamAName, lpA),
                              PlayerScore(state.teamBName, lpB),
                            ],
                          ),
                          text:
                              '${l10n.get('game_volleyball')}: ${state.teamAName} ${state.setsWonA}:${state.setsWonB} ${state.teamBName} 🏐',
                        );
                  },
                  icon: const Icon(Icons.share),
                  label: Text(l10n.get('share')),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _formatTimeRange(DateTime? start, DateTime? end) {
    String fmt(DateTime dt) =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (start != null && end != null) return '${fmt(start)} – ${fmt(end)}';
    if (start != null) return fmt(start);
    if (end != null) return '→ ${fmt(end)}';
    return '';
  }

  Future<void> _showExportFlow(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);

    // 1. Signature Team A
    final sigAResult = await showDialog<Uint8List>(
      context: context,
      builder: (ctx) => VolleyballSignatureDialog(
        title: l10n.getWith('vb_pdf_captain', [state.teamAName]),
      ),
    );
    if (sigAResult == null) return;
    // Empty bytes = skipped
    final Uint8List? sigA = sigAResult.isEmpty ? null : sigAResult;

    // 2. Signature Team B
    if (!context.mounted) return;
    final sigBResult = await showDialog<Uint8List>(
      context: context,
      builder: (ctx) => VolleyballSignatureDialog(
        title: l10n.getWith('vb_pdf_captain', [state.teamBName]),
      ),
    );
    if (sigBResult == null) return;
    final Uint8List? sigB = sigBResult.isEmpty ? null : sigBResult;

    // 3. Signature Referee
    if (!context.mounted) return;
    final sigRefResult = await showDialog<Uint8List>(
      context: context,
      builder: (ctx) =>
          VolleyballSignatureDialog(title: l10n.get('vb_pdf_referee')),
    );
    if (sigRefResult == null) return;
    final Uint8List? sigRef = sigRefResult.isEmpty ? null : sigRefResult;

    // 4. Generate PDF
    if (!context.mounted) return;
    await VolleyballPdfService.generateAndPrintReport(
      context: context,
      state: state,
      signatureA: sigA,
      signatureB: sigB,
      signatureRef: sigRef,
    );
  }
}


class _FinishedTeamScore extends StatelessWidget {
  final String name;
  final int sets;
  final Color color;
  const _FinishedTeamScore({
    required this.name,
    required this.sets,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          name,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        Text(
          '$sets',
          style: TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.w900,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
