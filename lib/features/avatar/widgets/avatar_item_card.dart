import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/avatar/data/avatar_catalog.dart';
import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:habit_spark/features/avatar/widgets/avatar_view.dart';
import 'package:material_ui/material_ui.dart';

class AvatarItemCard extends StatelessWidget {
  const AvatarItemCard({
    super.key,
    required this.item,
    required this.isUnlocked,
    required this.isEquipped,
    required this.canAfford,
    required this.onBuy,
    required this.onEquip,
    required this.onUnequip,
    required this.onLockedTap,
  });

  final AvatarItem item;
  final bool isUnlocked;
  final bool isEquipped;
  final bool canAfford;
  final VoidCallback onBuy;
  final VoidCallback onEquip;
  final VoidCallback onUnequip;
  final VoidCallback onLockedTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final itemName = AvatarCatalog.localizedItemName(l10n, item.id);
    final isMilestoneLocked = item.isMilestone && !isUnlocked;

    return Card(
      key: ValueKey<String>('avatar_item_${item.id}'),
      color: isEquipped
          ? colorScheme.primaryContainer.withValues(alpha: 0.35)
          : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isEquipped ? colorScheme.primary : colorScheme.outlineVariant,
          width: isEquipped ? 1.8 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: isMilestoneLocked ? 0.55 : 1.0,
                  child: AvatarItemPreview(item: item, size: 78),
                ),
                if (isMilestoneLocked)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        shape: BoxShape.circle,
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else if (isEquipped)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              itemName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: _buildActionButton(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    if (isEquipped) {
      return Tooltip(
        message: l10n.avatarUnequipTooltip,
        child: FilledButton.tonalIcon(
          onPressed: onUnequip,
          icon: const Icon(Icons.check_rounded, size: 16),
          label: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(l10n.avatarEquippedButton, maxLines: 1),
          ),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
          ),
        ),
      );
    }

    if (isUnlocked) {
      return FilledButton(
        onPressed: onEquip,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(l10n.avatarEquipButton, maxLines: 1),
        ),
      );
    }

    if (item.isMilestone) {
      return OutlinedButton.icon(
        onPressed: onLockedTap,
        icon: const Icon(Icons.lock_outline_rounded, size: 15),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l10n.avatarLockedMilestone(item.requiredStreak!),
            maxLines: 1,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          foregroundColor: colorScheme.onSurfaceVariant,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: onBuy,
      icon: Icon(
        Icons.stars_rounded,
        size: 16,
        color: canAfford ? colorScheme.primary : colorScheme.onSurfaceVariant,
      ),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(l10n.avatarBuyForTokens(item.price!), maxLines: 1),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        foregroundColor: canAfford
            ? colorScheme.primary
            : colorScheme.onSurfaceVariant,
        side: BorderSide(
          color: canAfford ? colorScheme.primary : colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
