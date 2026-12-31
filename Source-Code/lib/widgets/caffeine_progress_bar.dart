import 'package:material_ui/material_ui.dart';

class CaffeineProgressBar extends StatelessWidget {
  const CaffeineProgressBar({
    super.key,
    required this.currentMg,
    required this.goalMg,
    this.height = 10,
    this.onHero = false,
    this.showHeader = false,
    this.barKey,
  });

  final int currentMg;
  final int goalMg;
  final double height;
  final bool onHero;
  final bool showHeader;
  final Key? barKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final safeGoal = goalMg > 0 ? goalMg : 400;
    final safeCurrent = currentMg < 0 ? 0 : currentMg;
    final targetProgress = (safeCurrent / safeGoal).clamp(0.0, 1.0);
    final percent = ((safeCurrent / safeGoal) * 100).round();
    final isOverLimit = safeCurrent > safeGoal;
    final isNearLimit = !isOverLimit && safeCurrent >= (safeGoal * 0.8);

    final Color fillColor;
    final Color trackColor;
    final Color labelColor;

    if (onHero) {
      fillColor = isOverLimit
          ? const Color(0xFFFFB4AB)
          : (isNearLimit ? const Color(0xFFFFE082) : Colors.white);
      trackColor = Colors.white.withValues(alpha: 0.24);
      labelColor = Colors.white.withValues(alpha: 0.92);
    } else {
      fillColor = isOverLimit
          ? colors.error
          : (isNearLimit ? const Color(0xFFD97706) : colors.primary);
      trackColor = colors.surfaceContainerHighest;
      labelColor = colors.onSurfaceVariant;
    }

    final statusText = isOverLimit
        ? '${safeCurrent - safeGoal} mg over goal'
        : (isNearLimit
            ? 'Close to limit'
            : '${safeGoal - safeCurrent} mg remaining');

    return Semantics(
      label:
          '$safeCurrent of $safeGoal milligrams, $percent percent of daily goal',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Goal progress',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: labelColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$percent% · $statusText',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isOverLimit ? fillColor : labelColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: targetProgress),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  key: barKey,
                  value: value,
                  minHeight: height,
                  backgroundColor: trackColor,
                  valueColor: AlwaysStoppedAnimation<Color>(fillColor),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
