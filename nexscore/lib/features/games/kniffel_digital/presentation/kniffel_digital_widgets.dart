part of 'kniffel_digital_screen.dart';

extension _KniffelDigitalHelpers on _KniffelDigitalScreenState {
  List<Widget> _buildUpperSection(
    WidgetRef ref,
    KniffelDigitalState state,
    List<KniffelCategory> available,
  ) {
    final categories = [
      (KniffelCategory.ones, 'Einser (1)'),
      (KniffelCategory.twos, 'Zweier (2)'),
      (KniffelCategory.threes, 'Dreier (3)'),
      (KniffelCategory.fours, 'Vierer (4)'),
      (KniffelCategory.fives, 'Fünfer (5)'),
      (KniffelCategory.sixes, 'Sechser (6)'),
    ];
    return categories
        .map(
          (entry) =>
              _buildCategoryTile(ref, state, entry.$1, entry.$2, available),
        )
        .toList();
  }

  List<Widget> _buildLowerSection(
    WidgetRef ref,
    KniffelDigitalState state,
    List<KniffelCategory> available,
  ) {
    final categories = [
      (KniffelCategory.threeOfAKind, 'Dreierpasch'),
      (KniffelCategory.fourOfAKind, 'Viererpasch'),
      (KniffelCategory.fullHouse, 'Full House (25)'),
      (KniffelCategory.smallStraight, 'Kleine Straße (30)'),
      (KniffelCategory.largeStraight, 'Große Straße (40)'),
      (KniffelCategory.kniffel, 'Kniffel! (50)'),
      (KniffelCategory.chance, 'Chance'),
    ];
    return categories
        .map(
          (entry) =>
              _buildCategoryTile(ref, state, entry.$1, entry.$2, available),
        )
        .toList();
  }

  Widget _buildCategoryTile(
    WidgetRef ref,
    KniffelDigitalState state,
    KniffelCategory category,
    String label,
    List<KniffelCategory> available,
  ) {
    final pState = state.playerStates[state.currentPlayerId!]!;
    final isAvailable = available.contains(category);
    final existing = pState.scores[category];
    final potentialScore = isAvailable
        ? ref.read(kniffelDigitalProvider.notifier).calculateScore(category)
        : null;

    return ListTile(
      dense: true,
      title: Text(
        label,
        style: TextStyle(
          color: isAvailable ? null : Colors.grey,
          fontWeight: isAvailable ? FontWeight.w500 : FontWeight.normal,
        ),
      ),
      trailing: existing != null
          ? Text(
              '$existing',
              style: const TextStyle(fontWeight: FontWeight.bold),
            )
          : potentialScore != null
          ? Chip(
              label: Text('$potentialScore'),
              backgroundColor: potentialScore > 0
                  ? Colors.green.withValues(alpha: 0.15)
                  : Colors.red.withValues(alpha: 0.1),
            )
          : null,
      onTap: isAvailable && state.phase == KniffelDigitalPhase.scoring
          ? () => ref
                .read(kniffelDigitalProvider.notifier)
                .scoreCategory(category)
          : null,
    );
  }


  void _showSettingsDialog(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final state = ref.read(kniffelDigitalProvider);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.get('game_settings')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.casino_outlined),
              title: const Text('Rolls per turn'),
              trailing: const Text('3'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.star_outline),
              title: const Text('Upper bonus'),
              trailing: const Text('+35 at 63 pts'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.layers_outlined),
              title: const Text('Round progress'),
              trailing: Text(
                '${state.roundNumber}/13',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _confirmReset(context, ref, l10n);
            },
            child: Text(l10n.get('game_reset')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.get('ok')),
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
        title: Text(l10n.get('finishGame')),
        content: Text(l10n.get('finishGameConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.get('cancel')),
          ),
          FilledButton(
            onPressed: () {
              final state = ref.read(kniffelDigitalProvider);
              final players = ref.read(activePlayersProvider);
              _showWinner(context, state, players);
              ref.read(kniffelDigitalProvider.notifier).finishGame();
              Navigator.pop(context);
            },
            child: Text(l10n.get('ok')),
          ),
        ],
      ),
    );
  }

  void _confirmReset(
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
          FilledButton(
            onPressed: () {
              ref.read(kniffelDigitalProvider.notifier).resetGame();
              Navigator.pop(context);
            },
            child: Text(l10n.get('ok')),
          ),
        ],
      ),
    );
  }
}

/// Interactive die widget with hold indicator.
class _DieWidget extends StatelessWidget {
  final int value;
  final bool isHeld;
  final bool hasRolled;

  const _DieWidget({
    required this.value,
    required this.isHeld,
    required this.hasRolled,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: isHeld
            ? Theme.of(context).colorScheme.primaryContainer
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHeld
              ? Theme.of(context).colorScheme.primary
              : Colors.grey.withValues(alpha: 0.3),
          width: isHeld ? 3 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isHeld
                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.1),
            blurRadius: isHeld ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              hasRolled ? _dieEmoji(value) : '🎲',
              style: const TextStyle(fontSize: 24),
            ),
            if (isHeld)
              Text(
                'HALTEN',
                style: TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _dieEmoji(int value) {
    return switch (value) {
      1 => '⚀',
      2 => '⚁',
      3 => '⚂',
      4 => '⚃',
      5 => '⚄',
      6 => '⚅',
      _ => '🎲',
    };
  }
}
