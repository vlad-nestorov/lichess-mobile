import 'package:dartchess/dartchess.dart';
import 'package:lichess_mobile/src/model/common/chess.dart';
import 'package:lichess_mobile/src/model/engine/practice_comment.dart';
import 'package:lichess_mobile/src/styles/lichess_colors.dart';
import 'package:lichess_mobile/src/styles/styles.dart';
import 'package:lichess_mobile/src/utils/l10n_context.dart';
import 'package:material_ui/material_ui.dart';

/// How a [MoveVerdict] is shown, the same in practice chapters and in offline computer games.
extension MoveVerdictDisplay on MoveVerdict {
  IconData get icon => switch (this) {
    .goodMove => Icons.check_circle,
    .notBest => Icons.info,
    .inaccuracy => Icons.help,
    .mistake => Icons.error,
    .blunder => Icons.cancel,
  };

  Color get color => switch (this) {
    .goodMove || .notBest => Colors.lightGreen,
    .inaccuracy => LichessColors.inaccuracy,
    .mistake => LichessColors.mistake,
    .blunder => LichessColors.blunder,
  };

  String label(BuildContext context) => switch (this) {
    .goodMove => context.l10n.studyGoodMove,
    .notBest => context.l10n.mobileGoodMoveButThereIsBetter,
    .inaccuracy => context.l10n.inaccuracy,
    .mistake => context.l10n.mistake,
    .blunder => context.l10n.blunder,
  };
}

/// The verdict on a move, with the best move (or another good one) under it when there is one.
///
/// With [hideBestMove], the move is kept behind a "See best move" button, so that the player can
/// try again without being told the answer. Revealing it only lasts for this verdict: the next one
/// is hidden again.
///
/// Once shown, tapping the move calls [onShowOnBoard], when given, and [isShownOnBoard] highlights
/// it. The icon and the rest of the layout are left to the screen.
class const MoveVerdictFeedback({
  required final MoveVerdict verdict,
  final SanMove? bestMove,
  final bool hideBestMove = false,
  final ValueChanged<NormalMove>? onShowOnBoard,
  final bool isShownOnBoard = false,

  /// The style of the verdict, drawn in its color. Defaults to [Styles.callout].
  final TextStyle? verdictStyle,

  /// The style of the line of the move, or of the button that reveals it.
  final TextStyle? moveStyle,
  super.key,
}) extends StatefulWidget {
  @override
  State<MoveVerdictFeedback> createState() => _MoveVerdictFeedbackState();
}

class _MoveVerdictFeedbackState() extends State<MoveVerdictFeedback> {
  bool _revealed = false;

  @override
  void didUpdateWidget(MoveVerdictFeedback oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.verdict != widget.verdict || oldWidget.bestMove != widget.bestMove) {
      _revealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.verdict.color;
    final bestMove = widget.bestMove;
    final moveStyle = widget.moveStyle ?? TextStyle(fontSize: 16, color: textShade(context, 0.7));

    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      children: [
        Text(
          widget.verdict.label(context),
          style: (widget.verdictStyle ?? Styles.callout).copyWith(color: color),
        ),
        if (bestMove != null)
          if (widget.hideBestMove && !_revealed)
            Semantics(
              button: true,
              child: Material(
                color: color.withValues(alpha: 0.15),
                shape: const StadiumBorder(),
                clipBehavior: .antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _revealed = true),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 1.0),
                    child: Row(
                      mainAxisSize: .min,
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: (moveStyle.fontSize ?? 14.0) + 2.0,
                          color: moveStyle.color,
                        ),
                        const SizedBox(width: 4.0),
                        Text(context.l10n.seeBestMove, style: moveStyle),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            GestureDetector(
              onTap: switch ((widget.onShowOnBoard, bestMove.move)) {
                (final onShowOnBoard?, final NormalMove move) => () => onShowOnBoard(move),
                _ => null,
              },
              child: Text.rich(
                _bestMoveSpan(context, bestMove, color),
                style: moveStyle,
              ),
            ),
      ],
    );
  }

  /// "Best was X" (or "Another was X" after a good move), with the move stood out.
  TextSpan _bestMoveSpan(BuildContext context, SanMove bestMove, Color color) {
    final san = bestMove.san;
    final text = widget.verdict == .goodMove
        ? context.l10n.anotherWasX(san)
        : context.l10n.bestWasX(san);
    final index = text.indexOf(san);
    final (before, after) = index < 0
        ? ('$text ', '')
        : (text.substring(0, index), text.substring(index + san.length));
    return TextSpan(
      children: [
        TextSpan(text: before),
        TextSpan(
          text: san,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: widget.isShownOnBoard ? color : null,
            decoration: widget.onShowOnBoard != null ? TextDecoration.underline : null,
            decorationStyle: TextDecorationStyle.dotted,
          ),
        ),
        TextSpan(text: after),
      ],
    );
  }
}
