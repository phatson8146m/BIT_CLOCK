import 'pixel_frame.dart';

class PixelProject {
  String id;
  String name;
  List<PixelFrame> frames;
  int currentFrameIndex;
  int animationSpeedMs; // milliseconds per frame
  int gridWidth;
  int gridHeight;

  PixelProject({
    required this.id,
    required this.name,
    List<PixelFrame>? frames,
    this.currentFrameIndex = 0,
    this.animationSpeedMs = 500,
    this.gridWidth = 16,
    this.gridHeight = 16,
  }) : frames = frames ??
            [
              PixelFrame(
                id: '${id}_frame_0',
                gridWidth: 16,
                gridHeight: 16,
              )
            ];

  PixelFrame get currentFrame {
    if (frames.isEmpty) {
      final f = PixelFrame(
          id: '${id}_frame_0', gridWidth: gridWidth, gridHeight: gridHeight);
      frames.add(f);
      return f;
    }
    final idx = currentFrameIndex.clamp(0, frames.length - 1);
    return frames[idx];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'currentFrameIndex': currentFrameIndex,
      'animationSpeedMs': animationSpeedMs,
      'gridWidth': gridWidth,
      'gridHeight': gridHeight,
      'frames': frames.map((f) => f.toJson()).toList(),
    };
  }

  factory PixelProject.fromJson(Map<String, dynamic> json) {
    final int gw = (json['gridWidth'] as int?) ?? 16;
    final int gh = (json['gridHeight'] as int?) ?? 16;
    final List<dynamic> rawFrames = (json['frames'] as List<dynamic>?) ?? [];
    final List<PixelFrame> parsedFrames =
        rawFrames.map((f) => PixelFrame.fromJson(f as Map<String, dynamic>)).toList();
    if (parsedFrames.isEmpty) {
      parsedFrames.add(PixelFrame(
          id: '${json['id']}_frame_0', gridWidth: gw, gridHeight: gh));
    }
    return PixelProject(
      id: json['id'] as String,
      name: json['name'] as String,
      frames: parsedFrames,
      currentFrameIndex: (json['currentFrameIndex'] as int?) ?? 0,
      animationSpeedMs: (json['animationSpeedMs'] as int?) ?? 500,
      gridWidth: gw,
      gridHeight: gh,
    );
  }
}
