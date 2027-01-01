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

enum AvatarAnchor { none, headTop, face, neck, back }

class AvatarLayerItem {
  const AvatarLayerItem({
    required this.id,
    required this.assetId,
    required this.code,
    this.anchor = AvatarAnchor.none,
    this.hidesHairTop = false,
  });

  final String id;
  final String? assetId;
  final String code;
  final AvatarAnchor anchor;
  final bool hidesHairTop;
}

class AvatarAssemblyPlan {
  const AvatarAssemblyPlan({
    required this.orderedSlots,
    required this.hairNode,
    required this.useCappedHair,
    required this.glassesEyeOffsetVoxels,
    required this.hasAnchorConflict,
  });

  final List<String> orderedSlots;
  final String hairNode;
  final bool useCappedHair;
  final int glassesEyeOffsetVoxels;
  final bool hasAnchorConflict;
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
      anchor: AvatarAnchor.face,
    ),
    AvatarLayerItem(
      id: 'beanie_01',
      assetId: 'characters.avatar_accessory_beanie_01',
      code: 'beanie',
      anchor: AvatarAnchor.headTop,
      hidesHairTop: true,
    ),
    AvatarLayerItem(
      id: 'headphones_01',
      assetId: 'characters.avatar_accessory_headphones_01',
      code: 'headphones',
      anchor: AvatarAnchor.headTop,
    ),
    AvatarLayerItem(
      id: 'scarf_01',
      assetId: 'characters.avatar_accessory_scarf_01',
      code: 'scarf',
      anchor: AvatarAnchor.neck,
    ),
    AvatarLayerItem(
      id: 'cap_01',
      assetId: 'characters.avatar_accessory_cap_01',
      code: 'cap',
      anchor: AvatarAnchor.headTop,
      hidesHairTop: true,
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

  static AvatarAssemblyPlan resolveAssembly({
    required String hairId,
    required String outfitId,
    required String accessoryId,
    required String expressionId,
  }) {
    final hair = hairItems.firstWhere(
      (item) => item.id == hairId,
      orElse: () => hairItems.first,
    );
    final accessory = accessoryItems.firstWhere(
      (item) => item.id == accessoryId,
      orElse: () => accessoryItems.first,
    );
    final useCapped = accessory.hidesHairTop;
    final hairNode =
        useCapped ? 'hair_${hair.code}_capped' : 'hair_${hair.code}';
    final glassesOffset = accessory.id == 'glasses_01' ? 1 : 0;
    return AvatarAssemblyPlan(
      orderedSlots: const ['base', 'outfit', 'expression', 'hair', 'accessory'],
      hairNode: hairNode,
      useCappedHair: useCapped,
      glassesEyeOffsetVoxels: glassesOffset,
      hasAnchorConflict: false,
    );
  }
}
