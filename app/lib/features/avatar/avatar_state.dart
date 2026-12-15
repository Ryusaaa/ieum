enum IeumCharacterState {
  idle,
  wave,
  cheer,
  celebrate,
  think,
  sadSoft,
  talk,
  listen,
  sleep,
  tryOn,
}

enum AvatarLayerCategory { hair, outfit, accessory, expression }

class AvatarLayerItem {
  const AvatarLayerItem({
    required this.id,
    required this.assetId,
    required this.code,
  });

  final String id;
  final String? assetId;
  final String code;
}

class AvatarLayerCatalog {
  AvatarLayerCatalog._();

  static const List<AvatarLayerItem> hairItems = [
    AvatarLayerItem(
      id: 'short_01',
      assetId: 'characters.avatar_hair_short_01',
      code: 'short',
    ),
    AvatarLayerItem(
      id: 'bob_01',
      assetId: 'characters.avatar_hair_bob_01',
      code: 'bob',
    ),
    AvatarLayerItem(
      id: 'bun_01',
      assetId: 'characters.avatar_hair_bun_01',
      code: 'bun',
    ),
    AvatarLayerItem(
      id: 'parted_01',
      assetId: 'characters.avatar_hair_parted_01',
      code: 'parted',
    ),
    AvatarLayerItem(
      id: 'wave_01',
      assetId: 'characters.avatar_hair_wave_01',
      code: 'wave',
    ),
  ];

  static const List<AvatarLayerItem> outfitItems = [
    AvatarLayerItem(
      id: 'casual_01',
      assetId: 'characters.avatar_outfit_casual_01',
      code: 'casual',
    ),
    AvatarLayerItem(
      id: 'hoodie_01',
      assetId: 'characters.avatar_outfit_hoodie_01',
      code: 'hoodie',
    ),
    AvatarLayerItem(
      id: 'cardigan_01',
      assetId: 'characters.avatar_outfit_cardigan_01',
      code: 'cardigan',
    ),
    AvatarLayerItem(
      id: 'hanbok_01',
      assetId: 'characters.avatar_outfit_hanbok_01',
      code: 'hanbok',
    ),
    AvatarLayerItem(
      id: 'jacket_01',
      assetId: 'characters.avatar_outfit_jacket_01',
      code: 'jacket',
    ),
  ];

  static const List<AvatarLayerItem> accessoryItems = [
    AvatarLayerItem(id: 'none', assetId: null, code: 'none'),
    AvatarLayerItem(
      id: 'glasses_01',
      assetId: 'characters.avatar_accessory_glasses_01',
      code: 'glasses',
    ),
    AvatarLayerItem(
      id: 'beanie_01',
      assetId: 'characters.avatar_accessory_beanie_01',
      code: 'beanie',
    ),
    AvatarLayerItem(
      id: 'headphones_01',
      assetId: 'characters.avatar_accessory_headphones_01',
      code: 'headphones',
    ),
    AvatarLayerItem(
      id: 'scarf_01',
      assetId: 'characters.avatar_accessory_scarf_01',
      code: 'scarf',
    ),
    AvatarLayerItem(
      id: 'cap_01',
      assetId: 'characters.avatar_accessory_cap_01',
      code: 'cap',
    ),
  ];

  static const List<AvatarLayerItem> expressionItems = [
    AvatarLayerItem(
      id: 'happy',
      assetId: 'characters.avatar_expression_happy',
      code: 'happy',
    ),
    AvatarLayerItem(
      id: 'neutral',
      assetId: 'characters.avatar_expression_neutral',
      code: 'neutral',
    ),
    AvatarLayerItem(
      id: 'proud',
      assetId: 'characters.avatar_expression_proud',
      code: 'proud',
    ),
    AvatarLayerItem(
      id: 'thinking',
      assetId: 'characters.avatar_expression_thinking',
      code: 'thinking',
    ),
    AvatarLayerItem(
      id: 'surprised',
      assetId: 'characters.avatar_expression_surprised',
      code: 'surprised',
    ),
  ];

  static List<AvatarLayerItem> itemsFor(AvatarLayerCategory category) {
    return switch (category) {
      AvatarLayerCategory.hair => hairItems,
      AvatarLayerCategory.outfit => outfitItems,
      AvatarLayerCategory.accessory => accessoryItems,
      AvatarLayerCategory.expression => expressionItems,
    };
  }

  static String? resolveAsset(List<AvatarLayerItem> items, String selectedId) {
    for (final item in items) {
      if (item.id == selectedId) {
        return item.assetId;
      }
    }
    return items.first.assetId;
  }
}
