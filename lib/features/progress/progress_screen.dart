import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/widgets/screen_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: ScreenPlaceholder(
        icon: Icons.insights_rounded,
        title: l10n.progressPlaceholderTitle,
        subtitle: l10n.progressPlaceholderSubtitle,
      ),
    );
  }
}
