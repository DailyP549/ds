import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Bold section heading used at the top of every content block.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: context.colors.onSurface,
          letterSpacing: -0.1,
        ),
      ),
    );
  }
}
