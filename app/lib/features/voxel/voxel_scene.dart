import 'dart:convert';

import 'package:flutter/services.dart';

typedef VoxelMap = Map<(int, int, int), String>;

class VoxelBox {
  const VoxelBox(this.x, this.y, this.z, this.w, this.d, this.h, this.color);

  factory VoxelBox.fromJson(List<dynamic> v) => VoxelBox(
        v[0] as int,
        v[1] as int,
        v[2] as int,
        v[3] as int,
        v[4] as int,
        v[5] as int,
        v[6] as String,
      );

  final int x;
  final int y;
  final int z;
  final int w;
  final int d;
  final int h;
  final String color;

  VoxelBox copy({int? x, int? y, int? z, int? w, int? d}) => VoxelBox(
        x ?? this.x,
        y ?? this.y,
        z ?? this.z,
        w ?? this.w,
        d ?? this.d,
        h,
        color,
      );
}

List<VoxelBox> _boxes(dynamic raw) => [
      for (final b in raw as List<dynamic>)
        VoxelBox.fromJson(b as List<dynamic>)
    ];

void fillVoxels(
  VoxelMap target,
  Iterable<VoxelBox> boxes, {
  Map<String, String> tokens = const {},
  int lift = 0,
  int? clipZ,
}) {
  for (final b in boxes) {
    final color = tokens[b.color] ?? b.color;
    for (var i = b.x; i < b.x + b.w; i++) {
      for (var j = b.y; j < b.y + b.d; j++) {
        for (var k = b.z + lift; k < b.z + lift + b.h; k++) {
          if (clipZ == null || k < clipZ) {
            target[(i, j, k)] = color;
          }
        }
      }
    }
  }
}

class AvatarLook {
  const AvatarLook({
    this.outfit = 'hoodie_01',
    this.expression = 'happy',
    this.hair = 'short_01',
    this.accessory = 'none',
    this.skin = 'base_skin_2',
    this.hairColor = 'hair',
  });

  final String outfit;
  final String expression;
  final String hair;
  final String accessory;
  final String skin;
  final String hairColor;

  String get key => '$outfit|$expression|$hair|$accessory|$skin|$hairColor';
}

enum VoxelItemKind { floor, rug, wall }

class VoxelFurniture {
  const VoxelFurniture({
    required this.id,
    required this.label,
    required this.category,
    required this.kind,
    required this.boxes,
    required this.frames,
  });

  final String id;
  final String label;
  final String category;
  final VoxelItemKind kind;
  final List<VoxelBox> boxes;
  final List<List<VoxelBox>> frames;

  List<VoxelBox> frameAt(int frame) => frames[frame % frames.length];

  int get width => boxes.fold(0, (m, b) => b.x + b.w > m ? b.x + b.w : m);

  int get depth => boxes.fold(0, (m, b) => b.y + b.d > m ? b.y + b.d : m);

  List<VoxelBox> rotated(int turns, [int frame = 0]) {
    var result = frameAt(frame);
    var size = depth;
    var other = width;
    for (var t = 0; t < turns % 4; t++) {
      final current = size;
      result = [
        for (final b in result)
          b.copy(x: current - b.y - b.d, y: b.x, w: b.d, d: b.w),
      ];
      size = other;
      other = current;
    }
    return result;
  }
}

class VoxelPose {
  const VoxelPose(this.fps, this.loop, this.frames);

  final int fps;
  final bool loop;
  final List<Map<String, dynamic>> frames;
}

class AvatarVoxelParts {
  const AvatarVoxelParts({
    required this.leftLeg,
    required this.rightLeg,
    required this.torsoOutfit,
    required this.leftArm,
    required this.rightArm,
    required this.headFace,
    required this.eyesBlink,
    required this.hairAccessory,
  });

  final VoxelMap leftLeg;
  final VoxelMap rightLeg;
  final VoxelMap torsoOutfit;
  final VoxelMap leftArm;
  final VoxelMap rightArm;
  final VoxelMap headFace;
  final VoxelMap eyesBlink;
  final VoxelMap hairAccessory;
}

class VoxelScene {
  VoxelScene._(this._json)
      : animFps = _json['animFps'] as int,
        tile = _json['tile'] as int,
        grid = _json['grid'] as int,
        wallHeight = _json['wallHeight'] as int,
        palette = {
          for (final e in (_json['palette'] as Map<String, dynamic>).entries)
            e.key: 0xFF000000 |
                int.parse((e.value as String).substring(1), radix: 16),
        },
        shade = [
          for (final v in _json['shade'] as List<dynamic>)
            (v as num).toDouble(),
        ],
        furniture = {
          for (final e in (_json['furniture'] as Map<String, dynamic>).entries)
            e.key: VoxelFurniture(
              id: e.key,
              label: e.value['label'] as String,
              category: e.value['category'] as String,
              kind: VoxelItemKind.values.byName(e.value['kind'] as String),
              boxes: _boxes(e.value['boxes']),
              frames: [
                for (final f in e.value['frames'] as List<dynamic>) _boxes(f),
              ],
            ),
        };

  factory VoxelScene.parse(String source) =>
      VoxelScene._(jsonDecode(source) as Map<String, dynamic>);

  static const String assetPath = 'assets/voxel/scene.json';

  static VoxelScene? _current;

  static VoxelScene? get current => _current;

  static Future<VoxelScene> load() async =>
      _current ??= VoxelScene.parse(await rootBundle.loadString(assetPath));

  final Map<String, dynamic> _json;
  final Expando<List<VoxelBox>> _boxCache = Expando<List<VoxelBox>>();
  final int animFps;
  final int tile;
  final int grid;
  final int wallHeight;
  final Map<String, int> palette;
  final List<double> shade;
  final Map<String, VoxelFurniture> furniture;

  Map<String, dynamic> get _avatar => _json['avatar'] as Map<String, dynamic>;

  VoxelPose pose(String name) {
    final raw = (_avatar['poses'] as Map<String, dynamic>)[name]
        as Map<String, dynamic>;
    return VoxelPose(
      raw['fps'] as int,
      raw['loop'] as bool,
      (raw['frames'] as List<dynamic>).cast<Map<String, dynamic>>(),
    );
  }

  Map<String, dynamic> _pick(String group, String id, String fallback) {
    final all = _avatar[group] as Map<String, dynamic>;
    return (all[id] ?? all[fallback]) as Map<String, dynamic>;
  }

  List<VoxelBox> _cachedBoxes(Object raw) {
    final hit = _boxCache[raw];
    if (hit != null) {
      return hit;
    }
    final parsed = _boxes(raw);
    _boxCache[raw] = parsed;
    return parsed;
  }

  VoxelMap composeAvatar(AvatarLook look, String poseName, int frameIndex) {
    final frames = pose(poseName).frames;
    final frame = frames[frameIndex % frames.length];
    final bob = frame['bob'] as int;
    final outfit = _pick('outfits', look.outfit, 'hoodie_01');
    final face = _pick('expressions', look.expression, 'happy');
    final accessory = _pick('accessories', look.accessory, 'none');
    final hairStyles = _avatar['hair'] as Map<String, dynamic>;
    final skins = _json['skins'] as Map<String, dynamic>;
    final tokens = <String, String>{
      r'$top': outfit['top'] as String,
      r'$bot': outfit['bot'] as String,
      r'$skin': (skins[look.skin] ?? skins['base_skin_2']) as String,
      r'$hair': palette.containsKey(look.hairColor) ? look.hairColor : 'hair',
    };
    final clip = accessory['hairClip'] as int?;
    final result = <(int, int, int), String>{};
    void add(dynamic raw, {int lift = 0, int? clipZ}) {
      if (raw is! Object) {
        return;
      }
      fillVoxels(
        result,
        _cachedBoxes(raw),
        tokens: tokens,
        lift: lift,
        clipZ: clipZ,
      );
    }

    add(frame['legs']);
    add(outfit['skirt']);
    add([_avatar['torso']], lift: bob);
    add(outfit['extra'], lift: bob);
    add(frame['arms'], lift: bob);
    add([_avatar['head']], lift: bob);
    add(frame['blink'] == true ? _avatar['blink'] : face['eyes'], lift: bob);
    add(face['face'], lift: bob);
    add(
      hairStyles[look.hair] ?? hairStyles['short_01'],
      lift: bob,
      clipZ: clip == null ? null : clip + bob,
    );
    add(accessory['boxes'], lift: bob);
    return result;
  }

  AvatarVoxelParts composeAvatarParts(
    AvatarLook look,
    String poseName,
    int frameIndex,
  ) {
    final frames = pose(poseName).frames;
    final frame = frames[frameIndex % frames.length];
    final bob = frame['bob'] as int;
    final outfit = _pick('outfits', look.outfit, 'hoodie_01');
    final face = _pick('expressions', look.expression, 'happy');
    final accessory = _pick('accessories', look.accessory, 'none');
    final hairStyles = _avatar['hair'] as Map<String, dynamic>;
    final skins = _json['skins'] as Map<String, dynamic>;
    final tokens = <String, String>{
      r'$top': outfit['top'] as String,
      r'$bot': outfit['bot'] as String,
      r'$skin': (skins[look.skin] ?? skins['base_skin_2']) as String,
      r'$hair': palette.containsKey(look.hairColor) ? look.hairColor : 'hair',
    };
    final clip = accessory['hairClip'] as int?;

    final leftLeg = <(int, int, int), String>{};
    final rightLeg = <(int, int, int), String>{};
    final torsoOutfit = <(int, int, int), String>{};
    final leftArm = <(int, int, int), String>{};
    final rightArm = <(int, int, int), String>{};
    final headFace = <(int, int, int), String>{};
    final eyesBlink = <(int, int, int), String>{};
    final hairAccessory = <(int, int, int), String>{};

    void addTo(
      VoxelMap target,
      dynamic raw, {
      int lift = 0,
      int? clipZ,
    }) {
      if (raw is! Object) {
        return;
      }
      fillVoxels(
        target,
        _cachedBoxes(raw),
        tokens: tokens,
        lift: lift,
        clipZ: clipZ,
      );
    }

    final legsAll = <(int, int, int), String>{};
    addTo(legsAll, frame['legs']);
    for (final entry in legsAll.entries) {
      if (entry.key.$1 < 4) {
        leftLeg[entry.key] = entry.value;
      } else {
        rightLeg[entry.key] = entry.value;
      }
    }

    final armsAll = <(int, int, int), String>{};
    addTo(armsAll, frame['arms'], lift: bob);
    for (final entry in armsAll.entries) {
      if (entry.key.$1 < 4) {
        leftArm[entry.key] = entry.value;
      } else {
        rightArm[entry.key] = entry.value;
      }
    }

    addTo(torsoOutfit, outfit['skirt']);
    addTo(torsoOutfit, [_avatar['torso']], lift: bob);
    addTo(torsoOutfit, outfit['extra'], lift: bob);
    addTo(headFace, [_avatar['head']], lift: bob);
    addTo(headFace, face['eyes'], lift: bob);
    addTo(headFace, face['face'], lift: bob);
    addTo(eyesBlink, _avatar['blink'], lift: bob);
    addTo(
      hairAccessory,
      hairStyles[look.hair] ?? hairStyles['short_01'],
      lift: bob,
      clipZ: clip == null ? null : clip + bob,
    );
    addTo(hairAccessory, accessory['boxes'], lift: bob);

    return AvatarVoxelParts(
      leftLeg: leftLeg,
      rightLeg: rightLeg,
      torsoOutfit: torsoOutfit,
      leftArm: leftArm,
      rightArm: rightArm,
      headFace: headFace,
      eyesBlink: eyesBlink,
      hairAccessory: hairAccessory,
    );
  }
}
