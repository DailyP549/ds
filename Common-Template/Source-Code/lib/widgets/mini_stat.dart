import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Compact count + label pair shown inside the dashboard hero card.
class MiniStat extends StatelessWidget {
  const MiniStat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          value,
          style: TextStyle(
            color: colors.onPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 22,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: colors.onPrimary.withValues(alpha: 0.82),
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}
