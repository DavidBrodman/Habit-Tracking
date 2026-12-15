import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:habit_spark/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AvatarCatalog {
  static const List<AvatarItem> items = [
    // Backgrounds (4)
    AvatarItem(
      id: 'bg_meadow',
      slot: AvatarSlot.background,
      price: 15,
      primaryColor: Color(0xFF38BDF8),
      secondaryColor: Color(0xFF4ADE80),
    ),
    AvatarItem(
      id: 'bg_sunset',
      slot: AvatarSlot.background,
      price: 30,
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFFFDE047),
    ),
    AvatarItem(
      id: 'bg_night_sky',
      slot: AvatarSlot.background,
      price: 55,
      primaryColor: Color(0xFF1E1B4B),
      secondaryColor: Color(0xFF6366F1),
    ),
    AvatarItem(
      id: 'bg_aurora',
      slot: AvatarSlot.background,
      requiredStreak: 30,
      primaryColor: Color(0xFF0F172A),
      secondaryColor: Color(0xFF2DD4BF),
    ),

    // Outfits (4)
    AvatarItem(
      id: 'outfit_hoodie',
      slot: AvatarSlot.outfit,
      price: 20,
      primaryColor: Color(0xFF0F766E),
      secondaryColor: Color(0xFF5EEAD4),
    ),
    AvatarItem(
      id: 'outfit_sport',
      slot: AvatarSlot.outfit,
      price: 40,
      primaryColor: Color(0xFF1D4ED8),
      secondaryColor: Color(0xFFF8FAFC),
    ),
    AvatarItem(
      id: 'outfit_blazer',
      slot: AvatarSlot.outfit,
      price: 65,
      primaryColor: Color(0xFF334155),
      secondaryColor: Color(0xFFE2E8F0),
    ),
    AvatarItem(
      id: 'outfit_cape',
      slot: AvatarSlot.outfit,
      price: 90,
      primaryColor: Color(0xFFBE123C),
      secondaryColor: Color(0xFFF59E0B),
    ),

    // Accessories (4)
    AvatarItem(
      id: 'acc_glasses',
      slot: AvatarSlot.accessory,
      price: 25,
      primaryColor: Color(0xFF1E293B),
      secondaryColor: Color(0xFF93C5FD),
    ),
    AvatarItem(
      id: 'acc_scarf',
      slot: AvatarSlot.accessory,
      price: 35,
      primaryColor: Color(0xFFB91C1C),
      secondaryColor: Color(0xFFFBBF24),
    ),
    AvatarItem(
      id: 'acc_headphones',
      slot: AvatarSlot.accessory,
      price: 60,
      primaryColor: Color(0xFF4338CA),
      secondaryColor: Color(0xFFA5B4FC),
    ),
    AvatarItem(
      id: 'acc_spark_aura',
      slot: AvatarSlot.accessory,
      requiredStreak: 7,
      primaryColor: Color(0xFFF59E0B),
      secondaryColor: Color(0xFFFEF08A),
    ),

    // Hats (4)
    AvatarItem(
      id: 'hat_beanie',
      slot: AvatarSlot.hat,
      price: 20,
      primaryColor: Color(0xFFEA580C),
      secondaryColor: Color(0xFFFED7AA),
    ),
    AvatarItem(
      id: 'hat_cap',
      slot: AvatarSlot.hat,
      price: 45,
      primaryColor: Color(0xFF15803D),
      secondaryColor: Color(0xFFBBF7D0),
    ),
    AvatarItem(
      id: 'hat_wizard',
      slot: AvatarSlot.hat,
      price: 80,
      primaryColor: Color(0xFF6D28D9),
      secondaryColor: Color(0xFFFACC15),
    ),
    AvatarItem(
      id: 'hat_crown',
      slot: AvatarSlot.hat,
      requiredStreak: 100,
      primaryColor: Color(0xFFEAB308),
      secondaryColor: Color(0xFFEF4444),
    ),
  ];

  static List<AvatarItem> itemsForSlot(AvatarSlot slot) =>
      items.where((item) => item.slot == slot).toList();

  static List<AvatarItem> get milestoneItems =>
      items.where((item) => item.isMilestone).toList();

  static AvatarItem? byId(String? id) {
    if (id == null) return null;
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  static String localizedSlotName(AppLocalizations l10n, AvatarSlot slot) =>
      switch (slot) {
        AvatarSlot.background => l10n.avatarSlotBackground,
        AvatarSlot.outfit => l10n.avatarSlotOutfit,
        AvatarSlot.accessory => l10n.avatarSlotAccessory,
        AvatarSlot.hat => l10n.avatarSlotHat,
      };

  static String localizedItemName(AppLocalizations l10n, String itemId) =>
      switch (itemId) {
        'bg_meadow' => l10n.avatarItemBgMeadow,
        'bg_sunset' => l10n.avatarItemBgSunset,
        'bg_night_sky' => l10n.avatarItemBgNightSky,
        'bg_aurora' => l10n.avatarItemBgAurora,
        'outfit_hoodie' => l10n.avatarItemOutfitHoodie,
        'outfit_sport' => l10n.avatarItemOutfitSport,
        'outfit_blazer' => l10n.avatarItemOutfitBlazer,
        'outfit_cape' => l10n.avatarItemOutfitCape,
        'acc_glasses' => l10n.avatarItemAccGlasses,
        'acc_scarf' => l10n.avatarItemAccScarf,
        'acc_headphones' => l10n.avatarItemAccHeadphones,
        'acc_spark_aura' => l10n.avatarItemAccSparkAura,
        'hat_beanie' => l10n.avatarItemHatBeanie,
        'hat_cap' => l10n.avatarItemHatCap,
        'hat_wizard' => l10n.avatarItemHatWizard,
        'hat_crown' => l10n.avatarItemHatCrown,
        _ => itemId,
      };
}
