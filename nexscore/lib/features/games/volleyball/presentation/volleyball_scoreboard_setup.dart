part of 'volleyball_scoreboard.dart';

class _ScoreboardBody extends ConsumerWidget {
  final VolleyballGameState state;
  const _ScoreboardBody({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return OrientationBuilder(
      builder: (context, orientation) {
        if (orientation == Orientation.portrait) {
          return _PortraitScoreboard(state: state, l10n: l10n);
        } else {
          return _LandscapeScoreboard(state: state, l10n: l10n);
        }
      },
    );
  }
}

class _SetupMatchDialog extends ConsumerStatefulWidget {
  final bool isEditing;
  const _SetupMatchDialog({this.isEditing = false});

  @override
  ConsumerState<_SetupMatchDialog> createState() => _SetupMatchDialogState();
}

class _SetupMatchDialogState extends ConsumerState<_SetupMatchDialog> {
  late VolleyballType _type;
  late VolleyballRuleSet _ruleSet;
  late TextEditingController _controllerA;
  late TextEditingController _controllerB;
  int _setsToWin = 3;
  VolleyballSide _initialSide = VolleyballSide.left;

  @override
  void initState() {
    super.initState();
    final state = ref.read(volleyballStateProvider);
    _type = state.type;
    _ruleSet = state.ruleSet;
    _controllerA = TextEditingController(
      text: widget.isEditing ? state.teamAName : '',
    );
    _controllerB = TextEditingController(
      text: widget.isEditing ? state.teamBName : '',
    );
    _setsToWin = state.rules.setsToWin;
    _initialSide = state.teamASide;
  }

  @override
  void dispose() {
    _controllerA.dispose();
    _controllerB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // BVV always plays 3 sets (setsToWin=2), so hide the "Best of" selector
    final showSetsSelector = _ruleSet == VolleyballRuleSet.dvv;

    return AlertDialog(
      title: Text(l10n.get('game_volleyball')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Indoor / Beach selector
            SegmentedButton<VolleyballType>(
              segments: [
                ButtonSegment(
                  value: VolleyballType.indoor,
                  label: Text(l10n.get('vb_indoor')),
                  icon: const Icon(Icons.business),
                ),
                ButtonSegment(
                  value: VolleyballType.beach,
                  label: Text(l10n.get('vb_beach')),
                  icon: const Icon(Icons.beach_access),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (val) => setState(() => _type = val.first),
            ),
            const SizedBox(height: 12),
            // DVV / BVV rule set selector (only for indoor)
            if (_type == VolleyballType.indoor) ...[
              Text(
                l10n.get('vb_rule_set'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              SegmentedButton<VolleyballRuleSet>(
                segments: [
                  ButtonSegment(
                    value: VolleyballRuleSet.bvv,
                    label: Text(l10n.get('vb_rule_bvv')),
                  ),
                  ButtonSegment(
                    value: VolleyballRuleSet.dvv,
                    label: Text(l10n.get('vb_rule_dvv')),
                  ),
                ],
                selected: {_ruleSet},
                onSelectionChanged: (val) =>
                    setState(() => _ruleSet = val.first),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _controllerA,
              decoration: InputDecoration(
                labelText: l10n.get('vb_team_a'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controllerB,
              decoration: InputDecoration(
                labelText: l10n.get('vb_team_b'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.get('vb_sets'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              l10n.getWith('vb_players_count', ['4', '12']),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            if (showSetsSelector)
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('Best of 1')),
                  ButtonSegment(value: 2, label: Text('Best of 3')),
                  ButtonSegment(value: 3, label: Text('Best of 5')),
                ],
                selected: {_setsToWin},
                onSelectionChanged: (set) {
                  setState(() => _setsToWin = set.first);
                },
              )
            else
              Text(
                'Best of 3',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 24),
            Text(
              l10n.get('vb_starting_side'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<VolleyballSide>(
              segments: [
                ButtonSegment(
                  value: VolleyballSide.left,
                  label: Text(l10n.get('vb_side_left')),
                  icon: const Icon(Icons.align_horizontal_left),
                ),
                ButtonSegment(
                  value: VolleyballSide.right,
                  label: Text(l10n.get('vb_side_right')),
                  icon: const Icon(Icons.align_horizontal_right),
                ),
              ],
              selected: {_initialSide},
              onSelectionChanged: (set) =>
                  setState(() => _initialSide = set.first),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.get('cancel')),
        ),
        ElevatedButton(
          onPressed: () {
            final notifier = ref.read(volleyballStateProvider.notifier);
            if (widget.isEditing) {
              notifier.updateTeams(_controllerA.text, _controllerB.text);
            } else {
              notifier.setupMatch(
                type: _type,
                teamA: _controllerA.text.isEmpty
                    ? l10n.get('vb_team_a')
                    : _controllerA.text,
                teamB: _controllerB.text.isEmpty
                    ? l10n.get('vb_team_b')
                    : _controllerB.text,
                pA: [],
                pB: [],
                setsToWin: _ruleSet == VolleyballRuleSet.bvv ? 2 : _setsToWin,
                ruleSet: _type == VolleyballType.indoor
                    ? _ruleSet
                    : VolleyballRuleSet.dvv,
                initialSide: _initialSide,
              );
            }
            Navigator.pop(context);
          },
          child: Text(l10n.get('ok')),
        ),
      ],
    );
  }
}

