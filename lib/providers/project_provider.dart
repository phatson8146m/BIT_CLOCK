import 'dart:collection';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pixel_frame.dart';
import '../models/pixel_project.dart';

enum DrawTool { draw, erase, fill }

class ProjectProvider extends ChangeNotifier {
  static const String _prefsKey = 'bit_clock_projects';
  static const String _currentProjectKey = 'bit_clock_current_project';

  List<PixelProject> _projects = [];
  String? _currentProjectId;
  int _selectedColorIndex = 1; // default to black
  DrawTool _currentTool = DrawTool.draw;

  // Undo stack: maps projectId+frameId -> stack of pixel states
  final Map<String, List<List<List<int>>>> _undoStacks = {};
  static const int _maxUndoSteps = 20;

  List<PixelProject> get projects => UnmodifiableListView(_projects);

  PixelProject? get currentProject {
    if (_currentProjectId == null) return null;
    try {
      return _projects.firstWhere((p) => p.id == _currentProjectId);
    } catch (_) {
      return _projects.isNotEmpty ? _projects.first : null;
    }
  }

  int get selectedColorIndex => _selectedColorIndex;
  DrawTool get currentTool => _currentTool;

  Future<void> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final List<dynamic> jsonList = jsonDecode(raw) as List<dynamic>;
        _projects = jsonList
            .map((j) => PixelProject.fromJson(j as Map<String, dynamic>))
            .toList();
      } catch (e) {
        _projects = [];
      }
    }
    _currentProjectId = prefs.getString(_currentProjectKey);
    if (_currentProjectId != null &&
        !_projects.any((p) => p.id == _currentProjectId)) {
      _currentProjectId = _projects.isNotEmpty ? _projects.first.id : null;
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr =
        jsonEncode(_projects.map((p) => p.toJson()).toList());
    await prefs.setString(_prefsKey, jsonStr);
    if (_currentProjectId != null) {
      await prefs.setString(_currentProjectKey, _currentProjectId!);
    }
  }

  void addProject(String name) {
    final id = 'proj_${DateTime.now().millisecondsSinceEpoch}';
    final project = PixelProject(id: id, name: name);
    _projects.add(project);
    _currentProjectId = id;
    _save();
    notifyListeners();
  }

  void deleteProject(String projectId) {
    _projects.removeWhere((p) => p.id == projectId);
    if (_currentProjectId == projectId) {
      _currentProjectId = _projects.isNotEmpty ? _projects.first.id : null;
    }
    _undoStacks.removeWhere((key, _) => key.startsWith(projectId));
    _save();
    notifyListeners();
  }

  void setCurrentProject(String projectId) {
    _currentProjectId = projectId;
    _save();
    notifyListeners();
  }

  void renameProject(String projectId, String newName) {
    final idx = _projects.indexWhere((p) => p.id == projectId);
    if (idx >= 0) {
      _projects[idx].name = newName;
      _save();
      notifyListeners();
    }
  }

  // Frame management
  void addFrame(String projectId) {
    final project = _getProject(projectId);
    if (project == null) return;
    final frameId =
        '${projectId}_frame_${DateTime.now().millisecondsSinceEpoch}';
    project.frames.add(PixelFrame(
      id: frameId,
      gridWidth: project.gridWidth,
      gridHeight: project.gridHeight,
    ));
    project.currentFrameIndex = project.frames.length - 1;
    _save();
    notifyListeners();
  }

  void duplicateFrame(String projectId, int frameIndex) {
    final project = _getProject(projectId);
    if (project == null) return;
    if (frameIndex < 0 || frameIndex >= project.frames.length) return;
    final source = project.frames[frameIndex];
    final newId =
        '${projectId}_frame_${DateTime.now().millisecondsSinceEpoch}';
    final newFrame = source.copyWith(id: newId);
    project.frames.insert(frameIndex + 1, newFrame);
    project.currentFrameIndex = frameIndex + 1;
    _save();
    notifyListeners();
  }

  void deleteFrame(String projectId, int frameIndex) {
    final project = _getProject(projectId);
    if (project == null) return;
    if (project.frames.length <= 1) return; // keep at least 1 frame
    final frameId = project.frames[frameIndex].id;
    project.frames.removeAt(frameIndex);
    _undoStacks.remove('${projectId}_$frameId');
    if (project.currentFrameIndex >= project.frames.length) {
      project.currentFrameIndex = project.frames.length - 1;
    }
    _save();
    notifyListeners();
  }

  void selectFrame(String projectId, int frameIndex) {
    final project = _getProject(projectId);
    if (project == null) return;
    project.currentFrameIndex =
        frameIndex.clamp(0, project.frames.length - 1);
    notifyListeners();
  }

  void setAnimationSpeed(String projectId, int ms) {
    final project = _getProject(projectId);
    if (project == null) return;
    project.animationSpeedMs = ms.clamp(50, 5000);
    _save();
    notifyListeners();
  }

  // Pixel editing
  void updatePixel(String projectId, int frameIndex, int x, int y) {
    final project = _getProject(projectId);
    if (project == null) return;
    if (frameIndex < 0 || frameIndex >= project.frames.length) return;
    final frame = project.frames[frameIndex];
    if (y < 0 || y >= frame.gridHeight || x < 0 || x >= frame.gridWidth) return;

    int colorIdx = _currentTool == DrawTool.erase ? 0 : _selectedColorIndex;

    if (frame.pixels[y][x] == colorIdx) return; // no change

    _pushUndo(projectId, frame);
    frame.pixels[y][x] = colorIdx;
    notifyListeners();
  }

  void fillArea(String projectId, int frameIndex, int x, int y) {
    final project = _getProject(projectId);
    if (project == null) return;
    if (frameIndex < 0 || frameIndex >= project.frames.length) return;
    final frame = project.frames[frameIndex];
    if (y < 0 || y >= frame.gridHeight || x < 0 || x >= frame.gridWidth) return;

    int newColor = _currentTool == DrawTool.erase ? 0 : _selectedColorIndex;
    int oldColor = frame.pixels[y][x];

    if (oldColor == newColor) return;

    _pushUndo(projectId, frame);
    _iterativeFloodFill(frame.pixels, x, y, newColor, oldColor,
        frame.gridWidth, frame.gridHeight);
    notifyListeners();
    _save();
  }

  void clearFrame(String projectId, int frameIndex) {
    final project = _getProject(projectId);
    if (project == null) return;
    if (frameIndex < 0 || frameIndex >= project.frames.length) return;
    final frame = project.frames[frameIndex];
    _pushUndo(projectId, frame);
    frame.clear();
    _save();
    notifyListeners();
  }

  void setColor(int index) {
    _selectedColorIndex = index;
    notifyListeners();
  }

  void setTool(DrawTool tool) {
    _currentTool = tool;
    notifyListeners();
  }

  void undo(String projectId, int frameIndex) {
    final project = _getProject(projectId);
    if (project == null) return;
    if (frameIndex < 0 || frameIndex >= project.frames.length) return;
    final frame = project.frames[frameIndex];
    final stackKey = '${projectId}_${frame.id}';
    final stack = _undoStacks[stackKey];
    if (stack == null || stack.isEmpty) return;
    final prevPixels = stack.removeLast();
    for (int y = 0; y < frame.gridHeight; y++) {
      for (int x = 0; x < frame.gridWidth; x++) {
        frame.pixels[y][x] = prevPixels[y][x];
      }
    }
    notifyListeners();
    _save();
  }

  bool canUndo(String projectId, int frameIndex) {
    final project = _getProject(projectId);
    if (project == null) return false;
    if (frameIndex < 0 || frameIndex >= project.frames.length) return false;
    final frame = project.frames[frameIndex];
    final stackKey = '${projectId}_${frame.id}';
    return (_undoStacks[stackKey]?.isNotEmpty) ?? false;
  }

  // Save after draw strokes complete
  void saveState() {
    _save();
  }

  // Private helpers
  PixelProject? _getProject(String projectId) {
    try {
      return _projects.firstWhere((p) => p.id == projectId);
    } catch (_) {
      return null;
    }
  }

  void _pushUndo(String projectId, PixelFrame frame) {
    final stackKey = '${projectId}_${frame.id}';
    _undoStacks.putIfAbsent(stackKey, () => []);
    final stack = _undoStacks[stackKey]!;
    stack.add(frame.clonePixels());
    if (stack.length > _maxUndoSteps) {
      stack.removeAt(0);
    }
  }

  void _iterativeFloodFill(List<List<int>> pixels, int startX, int startY,
      int newColor, int oldColor, int width, int height) {
    final queue = Queue<(int, int)>();
    queue.add((startX, startY));
    while (queue.isNotEmpty) {
      final (x, y) = queue.removeFirst();
      if (x < 0 || y < 0 || x >= width || y >= height) continue;
      if (pixels[y][x] != oldColor) continue;
      pixels[y][x] = newColor;
      queue.add((x + 1, y));
      queue.add((x - 1, y));
      queue.add((x, y + 1));
      queue.add((x, y - 1));
    }
  }
}
