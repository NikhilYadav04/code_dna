import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum CompareWinner { left, right, tie }

class CompareRow extends StatelessWidget {
  final String label;
  final num leftValue;
  final num rightValue;
  final String suffix;
  final bool higherWins;

  const CompareRow({
    super.key,
    required this.label,
    required this.leftValue,
    required this.rightValue,
    this.suffix = '',
    this.higherWins = true,
  });

  CompareWinner get winner {
    if (leftValue == rightValue) return CompareWinner.tie;
    if (higherWins) {
      return leftValue > rightValue ? CompareWinner.left : CompareWinner.right;
    }
    return leftValue < rightValue ? CompareWinner.left : CompareWinner.right;
  }

  @override
  Widget build(BuildContext context) {
    final maxV = leftValue > rightValue ? leftValue : rightValue;
    final leftRatio =
        maxV == 0 ? 0.0 : (leftValue / maxV).clamp(0.0, 1.0).toDouble();
    final rightRatio =
        maxV == 0 ? 0.0 : (rightValue / maxV).clamp(0.0, 1.0).toDouble();
    final winnerKind = winner;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Center(
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textDim,
                fontSize: 8,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _bar(
                  ratio: leftRatio,
                  isWinner: winnerKind == CompareWinner.left,
                  alignRight: true,
                  color: AppColors.cyan,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 110,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$leftValue$suffix',
                      style: TextStyle(
                        color: winnerKind == CompareWinner.left
                            ? AppColors.cyan
                            : AppColors.textDim,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                    Text(
                      '$rightValue$suffix',
                      style: TextStyle(
                        color: winnerKind == CompareWinner.right
                            ? AppColors.pink
                            : AppColors.textDim,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _bar(
                  ratio: rightRatio,
                  isWinner: winnerKind == CompareWinner.right,
                  alignRight: false,
                  color: AppColors.pink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar({
    required double ratio,
    required bool isWinner,
    required bool alignRight,
    required Color color,
  }) {
    return Container(
      height: 8,
      alignment: alignRight ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: ratio,
        child: Container(
          height: 6,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: alignRight
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              end: alignRight
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              colors: [
                color.withValues(alpha: isWinner ? 1 : 0.6),
                color.withValues(alpha: 0.2),
              ],
            ),
            boxShadow: isWinner
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 8,
                    ),
                  ]
                : [],
          ),
        ),
      ),
    );
  }
}
