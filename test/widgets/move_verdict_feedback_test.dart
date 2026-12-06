import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/engine/practice_comment.dart';
import 'package:lichess_mobile/src/widgets/move_verdict_feedback.dart';
import 'package:material_ui/material_ui.dart';

import '../test_provider_scope.dart';

final _qf2 = SanMove('Qf2+', Move.parse('d4f2')!);
final _nf3 = SanMove('Nf3', Move.parse('g1f3')!);

Future<void> _pump(WidgetTester tester, Widget child) async {
  final app = await makeTestProviderScopeApp(
    tester,
    home: Material(child: Center(child: child)),
  );
  await tester.pumpWidget(app);
  await tester.pump();
}

void main() {
  testWidgets('shows the best move after a mistake', (tester) async {
    await _pump(tester, MoveVerdictFeedback(verdict: .blunder, bestMove: _qf2));

    expect(find.text('Blunder'), findsOneWidget);
    expect(find.text('Best was Qf2+'), findsOneWidget);
    expect(find.text('See best move'), findsNothing);
  });

  testWidgets('shows another good move after a good move', (tester) async {
    await _pump(tester, MoveVerdictFeedback(verdict: .goodMove, bestMove: _nf3));

    expect(find.text('Another was Nf3'), findsOneWidget);
  });

  testWidgets('shows the verdict only without a best move', (tester) async {
    await _pump(tester, const MoveVerdictFeedback(verdict: .mistake, hideBestMove: true));

    expect(find.text('Mistake'), findsOneWidget);
    expect(find.text('See best move'), findsNothing);
    expect(find.textContaining('Best was'), findsNothing);
  });

  testWidgets('hides the best move until revealed, for this verdict only', (tester) async {
    final bestMove = ValueNotifier<SanMove>(_qf2);
    addTearDown(bestMove.dispose);

    await _pump(
      tester,
      ValueListenableBuilder<SanMove>(
        valueListenable: bestMove,
        builder: (context, move, _) =>
            MoveVerdictFeedback(verdict: .blunder, bestMove: move, hideBestMove: true),
      ),
    );

    expect(find.text('Blunder'), findsOneWidget);
    expect(find.text('See best move'), findsOneWidget);
    expect(find.textContaining('Qf2+'), findsNothing);

    await tester.tap(find.text('See best move'));
    await tester.pump();

    expect(find.text('See best move'), findsNothing);
    expect(find.text('Best was Qf2+'), findsOneWidget);

    // The next mistake is hidden again.
    bestMove.value = _nf3;
    await tester.pump();

    expect(find.text('See best move'), findsOneWidget);
    expect(find.textContaining('Nf3'), findsNothing);
  });

  testWidgets('a revealed move can be shown on the board', (tester) async {
    final shown = <NormalMove>[];
    await _pump(
      tester,
      MoveVerdictFeedback(
        verdict: .mistake,
        bestMove: _qf2,
        hideBestMove: true,
        onShowOnBoard: shown.add,
      ),
    );

    await tester.tap(find.text('See best move'));
    await tester.pump();
    expect(shown, isEmpty, reason: 'revealing the move does not show it on the board');

    await tester.tap(find.text('Best was Qf2+'));
    await tester.pump();
    expect(shown, [_qf2.move]);
  });
}
