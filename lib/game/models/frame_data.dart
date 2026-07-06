import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class FrameRect {
  final double x, y, w, h;
  const FrameRect(this.x, this.y, this.w, this.h);

  factory FrameRect.fromJson(Map<String, dynamic> json) {
    return FrameRect(
      (json['x'] as num?)?.toDouble() ?? 0,
      (json['y'] as num?)?.toDouble() ?? 0,
      (json['w'] as num?)?.toDouble() ?? 0,
      (json['h'] as num?)?.toDouble() ?? 0,
    );
  }
}

class Frame {
  final String name;
  final FrameRect source;
  final FrameRect content;
  final FrameRect anchor;

  const Frame({
    required this.name,
    required this.source,
    required this.content,
    required this.anchor,
  });

  factory Frame.fromJson(Map<String, dynamic> json) {
    return Frame(
      name: json['name'] as String,
      source: FrameRect.fromJson(json['source'] as Map<String, dynamic>),
      content: FrameRect.fromJson(json['content'] as Map<String, dynamic>),
      anchor: FrameRect.fromJson(json['anchor'] as Map<String, dynamic>),
    );
  }
}

class AnimationData {
  final String name;
  final List<Frame> frames;

  const AnimationData({required this.name, required this.frames});

  factory AnimationData.fromJson(Map<String, dynamic> json) {
    final framesJson = json['frames'] as List<dynamic>;
    return AnimationData(
      name: json['name'] as String,
      frames: framesJson.map((f) => Frame.fromJson(f as Map<String, dynamic>)).toList(),
    );
  }
}

class FrameManifest {
  final String image;
  final List<Frame> frames;
  final List<AnimationData> animations;

  const FrameManifest({
    required this.image,
    required this.frames,
    required this.animations,
  });

  Frame frameByName(String name) {
    return frames.firstWhere((f) => f.name == name, orElse: () => frames.first);
  }

  List<Frame> animationByName(String name) {
    final anim = animations.where((a) => a.name == name).firstOrNull;
    return anim?.frames ?? frames.take(4).toList();
  }

  static Future<FrameManifest> load(String path) async {
    final jsonStr = await rootBundle.loadString(path);
    final json = jsonDecode(jsonStr) as Map<String, dynamic>;

    final framesJson = json['frames'] as List<dynamic>;
    final allFrames = framesJson.map((f) => Frame.fromJson(f as Map<String, dynamic>)).toList();

    List<AnimationData> animations = [];
    if (json.containsKey('animations')) {
      final animsJson = json['animations'] as List<dynamic>;
      animations = animsJson.map((a) => AnimationData.fromJson(a as Map<String, dynamic>)).toList();
    }

    return FrameManifest(
      image: json['image'] as String,
      frames: allFrames,
      animations: animations,
    );
  }
}
