import 'dart:ui' as ui;
import 'package:flame/extensions.dart';
import 'package:flame/sprite.dart';
import 'package:flame/flame.dart';
import '../constants.dart';
import '../models/frame_data.dart';

class GameData {
  final Map<String, FrameManifest> manifests = {};
  final Map<String, ui.Image> images = {};
  final Map<String, Sprite> sprites = {};
  final Map<String, Map<String, Sprite>> animSprites = {};
  bool loaded = false;

  Future<void> loadAll() async {
    await _loadAtlases();
    _buildSprites();
    loaded = true;
  }

  Future<void> _loadAtlases() async {
    final pairs = [
      ('objects', imagePaths['objects']!, frameUrls['objects']!),
      ('skinsA', imagePaths['skinsA']!, frameUrls['skinsA']!),
      ('skinsB', imagePaths['skinsB']!, frameUrls['skinsB']!),
      ('skinsC', imagePaths['skinsC']!, frameUrls['skinsC']!),
      ('zombie', imagePaths['zombie']!, frameUrls['zombie']!),
      ('platforms', imagePaths['platforms']!, frameUrls['platforms']!),
      ('enemies', imagePaths['enemies']!, frameUrls['enemies']!),
    ];

    for (final (key, imgPath, jsonPath) in pairs) {
      images[key] = await Flame.images.load(imgPath);
      final manifest = await FrameManifest.load(jsonPath);
      manifests[key] = manifest;
    }

    for (int i = 0; i < levelCount; i++) {
      final key = levelBgKeys[i];
      images[key] = await Flame.images.load(imagePaths[key]!);
    }

    images['rocket'] = await Flame.images.load(imagePaths['rocket']!);
    images['shield'] = await Flame.images.load(imagePaths['shield']!);
    images['heal'] = await Flame.images.load(imagePaths['heal']!);
  }

  void _buildSprites() {
    for (final entry in manifests.entries) {
      final key = entry.key;
      final manifest = entry.value;
      final image = images[key]!;

      for (final frame in manifest.frames) {
        sprites['$key.${frame.name}'] = Sprite(
          image,
          srcPosition: Vector2(frame.content.x, frame.content.y),
          srcSize: Vector2(frame.content.w, frame.content.h),
        );
      }
    }

    for (final entry in manifests.entries) {
      final key = entry.key;
      final manifest = entry.value;

      for (final anim in manifest.animations) {
        final map = <String, Sprite>{};
        for (final frame in anim.frames) {
          map[frame.name] = sprites['$key.${frame.name}']!;
        }
        animSprites[anim.name] = map;
      }
    }

    if (manifests.containsKey('zombie')) {
      final zFrames = manifests['zombie']!.frames;
      final map = <String, Sprite>{};
      for (final frame in zFrames) {
        map[frame.name] = sprites['zombie.${frame.name}']!;
      }
      animSprites['zombie'] = map;
    }
  }

  FrameManifest getManifest(String key) => manifests[key]!;
  ui.Image getImage(String key) => images[key]!;

  Sprite getSprite(String key) {
    return sprites[key] ?? sprites.values.first;
  }

  Map<String, Sprite> getSkinSprites(String skinId) {
    return animSprites[skinId] ?? animSprites['classic']!;
  }

  Sprite getPlatformFrame(int levelIndex) {
    final index = (levelIndex + 1).clamp(1, levelCount);
    return getSprite('platforms.level_$index');
  }

  Sprite getEnemyFrame(String type) {
    return getSprite('enemies.$type');
  }

  Sprite getObjectFrame(String name) {
    return getSprite('objects.$name');
  }

  Sprite get rocketSprite => _standaloneSprite('rocket');
  Sprite get shieldSprite => _standaloneSprite('shield');
  Sprite get healSprite => _standaloneSprite('heal');

  Sprite _standaloneSprite(String key) => sprites.putIfAbsent('_$key', () {
    final img = images[key]!;
    return Sprite(img, srcSize: Vector2(img.width.toDouble(), img.height.toDouble()));
  });

  ui.Image getLevelBg(int index) {
    return images[levelBgKeys[index]]!;
  }
}
