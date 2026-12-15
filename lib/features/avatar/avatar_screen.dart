import 'dart:async';

import 'package:flutter/services.dart';
import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/avatar/data/avatar_catalog.dart';
import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:habit_spark/features/avatar/widgets/avatar_item_card.dart';
import 'package:habit_spark/features/avatar/widgets/avatar_view.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AvatarScreen extends StatefulWidget {
  const AvatarScreen({super.key});

  @override
  State<AvatarScreen> createState() => _AvatarScreenState();
}

class _AvatarScreenState extends State<AvatarScreen> {
  AvatarSlot _selectedSlot = AvatarSlot.background;

  IconData _slotIcon(AvatarSlot slot) => switch (slot) {
    AvatarSlot.background => Icons.landscape_rounded,
    AvatarSlot.outfit => Icons.checkroom_rounded,
    AvatarSlot.accessory => Icons.auto_awesome_rounded,
    AvatarSlot.hat => Icons.workspace_premium_rounded,
  };

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }

  Future<void> _handleBuy(AvatarItem item) async {
    final l10n = context.l10n;
    final controller = context.read<HabitsController>();
    final result = await controller.purchaseAvatarItem(item);

    if (!mounted) return;
    switch (result.status) {
      case AvatarPurchaseStatus.success:
        unawaited(HapticFeedback.mediumImpact());
        final name = AvatarCatalog.localizedItemName(l10n, item.id);
        _showSnackBar(l10n.avatarPurchasedMessage(name));
      case AvatarPurchaseStatus.insufficientTokens:
        unawaited(HapticFeedback.selectionClick());
        _showSnackBar(l10n.avatarInsufficientTokens);
      case AvatarPurchaseStatus.alreadyOwned:
        break;
    }
  }

  Future<void> _handleEquip(AvatarItem item) async {
    unawaited(HapticFeedback.lightImpact());
    await context.read<HabitsController>().equipAvatarItem(item);
  }

  Future<void> _handleUnequip(AvatarSlot slot) async {
    unawaited(HapticFeedback.selectionClick());
    await context.read<HabitsController>().unequipAvatarSlot(slot);
  }

  void _handleLockedTap(AvatarItem item) {
    final required = item.requiredStreak;
    if (required == null) return;
    unawaited(HapticFeedback.selectionClick());
    _showSnackBar(context.l10n.avatarMilestoneRequirementMessage(required));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final controller = context.watch<HabitsController>();

    if (controller.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.avatarTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final slotItems = AvatarCatalog.itemsForSlot(_selectedSlot);
    final hasEquippedInSelectedSlot = controller.hasEquippedInSlot(
      _selectedSlot,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.avatarTitle)),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      AvatarView(
                        equipment: controller.avatarEquipment,
                        size: 164,
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.stars_rounded,
                                  size: 18,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.todayTokensLabel(
                                    controller.tokenBalance,
                                  ),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.emoji_events_rounded,
                                  size: 18,
                                  color: colorScheme.onSecondaryContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.avatarBestStreakLabel(
                                    l10n.progressDaysCount(
                                      controller.bestStreak,
                                    ),
                                  ),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Category switcher + optional slot unequip action
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  for (var i = 0; i < AvatarSlot.values.length; i++) ...[
                    ChoiceChip(
                      avatar: Icon(_slotIcon(AvatarSlot.values[i]), size: 18),
                      label: Text(
                        AvatarCatalog.localizedSlotName(
                          l10n,
                          AvatarSlot.values[i],
                        ),
                      ),
                      selected: _selectedSlot == AvatarSlot.values[i],
                      onSelected: (_) {
                        setState(() {
                          _selectedSlot = AvatarSlot.values[i];
                        });
                      },
                    ),
                    if (i < AvatarSlot.values.length - 1)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          if (hasEquippedInSelectedSlot)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _handleUnequip(_selectedSlot),
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: Text(l10n.avatarUnequipSlotButton),
                  ),
                ),
              ),
            ),
          // Item cards grid
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 200,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = slotItems[index];
                final isUnlocked = controller.isAvatarItemUnlocked(item);
                final isEquipped = controller.isAvatarItemEquipped(item);
                final canAfford =
                    item.price != null && controller.tokenBalance >= item.price!;

                return AvatarItemCard(
                  item: item,
                  isUnlocked: isUnlocked,
                  isEquipped: isEquipped,
                  canAfford: canAfford,
                  onBuy: () => _handleBuy(item),
                  onEquip: () => _handleEquip(item),
                  onUnequip: () => _handleUnequip(item.slot),
                  onLockedTap: () => _handleLockedTap(item),
                );
              }, childCount: slotItems.length),
            ),
          ),
        ],
      ),
    );
  }
}
