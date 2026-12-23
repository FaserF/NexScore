import 'package:flutter_test/flutter_test.dart';
import 'package:nexscore/features/games/schafkopf_digital/models/bavarian_card_models.dart';
import 'package:nexscore/features/games/schafkopf_digital/models/schafkopf_digital_engine.dart';
import 'package:nexscore/features/games/schafkopf_digital/models/schafkopf_digital_state.dart';

void main() {
  late SchafkopfDigitalEngine engine;

  setUp(() {
    engine = SchafkopfDigitalEngine();
  });

  group('SchafkopfDigitalEngine - Initialization & Dealing', () {
    test('initializeGame sets up 4 players', () {
      final state = engine.initializeGame(['p1', 'p2', 'p3', 'p4']);
      expect(state.playerOrder.length, 4);
      expect(state.roundNumber, 1);
      expect(state.phase, SchafkopfDigitalPhase.gameSelect);
    });

    test('dealRound deals 8 cards to each player', () {
      var state = engine.initializeGame(['p1', 'p2', 'p3', 'p4']);
      state = engine.dealRound(state);
      expect(state.hands['p1']!.length, 8);
      expect(state.hands['p2']!.length, 8);
      expect(state.hands['p3']!.length, 8);
      expect(state.hands['p4']!.length, 8);
      expect(state.phase, SchafkopfDigitalPhase.gameSelect);
    });
  });

  group('SchafkopfDigitalEngine - Selecting & Playing Game', () {
    test('selectGame Sauspiel starts trick play and identifies partner', () {
      var state = engine.initializeGame(['p1', 'p2', 'p3', 'p4']);
      state = engine.dealRound(state);

      // Force called Ace exclusively into p3's hand (swap out if dealt elsewhere) to verify partner detection
      const grasAce = BavarianCard(id: 'gras_ass', suit: BavarianSuit.gras, rank: BavarianRank.ass);
      final hands = Map<String, List<BavarianCard>>.fromEntries(
        state.hands.entries.map((e) => MapEntry(e.key, List<BavarianCard>.from(e.value))),
      );
      if (!hands['p3']!.any((c) => c.id == grasAce.id)) {
        final displaced = hands['p3']![0];
        for (final pid in ['p1', 'p2', 'p4']) {
          final idx = hands[pid]!.indexWhere((c) => c.id == grasAce.id);
          if (idx != -1) {
            hands[pid]![idx] = displaced;
            break;
          }
        }
        hands['p3']![0] = grasAce;
      }
      state = state.copyWith(hands: hands);

      state = engine.selectGame(state, 'p1', SchafkopfDigitalGameType.sauspiel, calledSuit: BavarianSuit.gras);
      expect(state.gameType, SchafkopfDigitalGameType.sauspiel);
      expect(state.activePlayerId, 'p1');
      expect(state.partnerPlayerId, 'p3'); // Partner is holding the Ace
      expect(state.phase, SchafkopfDigitalPhase.playing);
    });
  });
}
