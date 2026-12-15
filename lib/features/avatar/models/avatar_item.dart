import 'package:material_ui/material_ui.dart';

enum AvatarSlot {
  background('background'),
  outfit('outfit'),
  accessory('accessory'),
  hat('hat');

  const AvatarSlot(this.storageValue);

  final String storageValue;

  static AvatarSlot? fromStorage(String? value) {
    for (final slot in values) {
      if (slot.storageValue == value) return slot;
    }
    return null;
  }
}

class AvatarItem {
  const AvatarItem({
    required this.id,
    required this.slot,
    required this.primaryColor,
    this.secondaryColor,
    this.price,
    this.requiredStreak,
    this.assetPath,
  }) : assert(
         (price != null) != (requiredStreak != null),
         'An avatar item must have either a token price or a milestone streak requirement.',
       );

  final String id;
  final AvatarSlot slot;
  final Color primaryColor;
  final Color? secondaryColor;

  /// Token price for shop items (`null` for exclusive milestone items).
  final int? price;

  /// Required best streak in days for exclusive milestone rewards (`null` for shop items).
  final int? requiredStreak;

  /// Optional PNG/SVG asset path for replacing vector placeholders in future versions.
  final String? assetPath;

  bool get isMilestone => requiredStreak != null;
}

class AvatarEquipment {
  const AvatarEquipment({
    this.background,
    this.outfit,
    this.accessory,
    this.hat,
  });

  final AvatarItem? background;
  final AvatarItem? outfit;
  final AvatarItem? accessory;
  final AvatarItem? hat;
}
