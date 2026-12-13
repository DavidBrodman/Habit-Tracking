import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/widgets/screen_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class AvatarScreen extends StatelessWidget {
  const AvatarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.avatarTitle)),
      body: ScreenPlaceholder(
        icon: Icons.face_rounded,
        title: l10n.avatarPlaceholderTitle,
        subtitle: l10n.avatarPlaceholderSubtitle,
      ),
    );
  }
}
