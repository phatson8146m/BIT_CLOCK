import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../models/pixel_project.dart';
import '../models/pixel_frame.dart';
import '../widgets/pixel_canvas.dart';
import '../widgets/color_palette.dart';
import '../theme/retro_theme.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final TransformationController _transformController =
      TransformationController();
  bool _isPreviewPlaying = false;
  Timer? _previewTimer;
  int _previewFrameIndex = 0;
  bool _isPaletteExpanded = true;

  @override
  void dispose() {
    _transformController.dispose();
    _previewTimer?.cancel();
    super.dispose();
  }

  void _togglePreview(PixelProject project) {
    setState(() {
      _isPreviewPlaying = !_isPreviewPlaying;
    });
    if (_isPreviewPlaying) {
      _previewTimer = Timer.periodic(
        Duration(milliseconds: project.animationSpeedMs),
        (_) {
          if (!mounted) return;
          setState(() {
            _previewFrameIndex =
                (_previewFrameIndex + 1) % project.frames.length;
          });
        },
      );
    } else {
      _previewTimer?.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        final project = provider.currentProject;
        if (project == null) {
          return Scaffold(
            backgroundColor: RetroColors.background,
            body: Center(
              child: Text(
                'NO PROJECT',
                style: GoogleFonts.pressStart2p(
                    fontSize: 14, color: RetroColors.red),
              ),
            ),
          );
        }

        final frameIdx = project.currentFrameIndex
            .clamp(0, project.frames.length - 1);
        final currentFrame = project.frames[frameIdx];

        return Scaffold(
          backgroundColor: RetroColors.background,
          appBar: _buildAppBar(context, project, provider, frameIdx),
          body: Column(
            children: [
              // Frame timeline
              _buildFrameTimeline(context, project, provider),

              // Main editor canvas
              Expanded(
                child: _buildCanvas(
                    context, project, currentFrame, frameIdx, provider),
              ),

              // Tool bar
              _buildToolBar(context, provider, project, frameIdx),

              // Color palette (collapsible)
              _buildPaletteSection(context, provider),
            ],
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(BuildContext context, PixelProject project,
      ProjectProvider provider, int frameIdx) {
    return AppBar(
      backgroundColor: RetroColors.background,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: RetroColors.neonGreen),
        onPressed: () {
          provider.saveState();
          Navigator.pop(context);
        },
      ),
      title: Text(
        project.name.toUpperCase(),
        style: GoogleFonts.pressStart2p(
          fontSize: 10,
          color: RetroColors.neonGreen,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      actions: [
        // Undo
        IconButton(
          icon: Icon(
            Icons.undo,
            color: provider.canUndo(project.id, frameIdx)
                ? RetroColors.cyan
                : RetroColors.darkGray,
          ),
          onPressed: provider.canUndo(project.id, frameIdx)
              ? () => provider.undo(project.id, frameIdx)
              : null,
        ),
        // Preview play/stop
        IconButton(
          icon: Icon(
            _isPreviewPlaying ? Icons.stop : Icons.play_arrow,
            color: RetroColors.yellow,
          ),
          onPressed: () => _togglePreview(project),
        ),
      ],
    );
  }

  Widget _buildFrameTimeline(BuildContext context, PixelProject project,
      ProjectProvider provider) {
    return Container(
      height: 68,
      decoration: const BoxDecoration(
        color: RetroColors.surface,
        border: Border(
          bottom: BorderSide(color: RetroColors.dimGreen, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Add frame button
          GestureDetector(
            onTap: () => provider.addFrame(project.id),
            child: Container(
              width: 56,
              margin: const EdgeInsets.all(8),
              decoration: pixelBorder(RetroColors.neonGreen),
              child: const Icon(Icons.add,
                  color: RetroColors.neonGreen, size: 24),
            ),
          ),

          // Frame list
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  vertical: 8, horizontal: 4),
              itemCount: project.frames.length,
              itemBuilder: (context, index) {
                final frame = project.frames[index];
                final isSelected =
                    index == project.currentFrameIndex;
                final displayIdx = _isPreviewPlaying
                    ? _previewFrameIndex
                    : project.currentFrameIndex;
                final isPlaying = _isPreviewPlaying &&
                    index == displayIdx % project.frames.length;

                return GestureDetector(
                  onTap: () {
                    if (!_isPreviewPlaying) {
                      provider.selectFrame(project.id, index);
                    }
                  },
                  onLongPress: () => _showFrameMenu(
                      context, project, provider, index),
                  child: Container(
                    margin:
                        const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isPlaying
                            ? RetroColors.yellow
                            : isSelected
                                ? RetroColors.cyan
                                : RetroColors.darkGray,
                        width: isSelected || isPlaying ? 2 : 1,
                      ),
                    ),
                    child: Stack(
                      children: [
                        PixelThumbnail(
                          frame: frame,
                          size: 48,
                          selected: isSelected,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            color: RetroColors.background
                                .withValues(alpha: 0.8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 2),
                            child: Text(
                              '${index + 1}',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 6,
                                color: isSelected
                                    ? RetroColors.cyan
                                    : RetroColors.darkGray,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFrameMenu(BuildContext context, PixelProject project,
      ProjectProvider provider, int frameIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: RetroColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => Container(
        decoration: pixelBorder(RetroColors.cyan,
            bgColor: RetroColors.surface),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'FRAME ${frameIndex + 1}',
              style: GoogleFonts.pressStart2p(
                  fontSize: 10, color: RetroColors.cyan),
            ),
            const SizedBox(height: 16),
            _FrameMenuButton(
              label: 'DUPLICATE',
              icon: Icons.copy,
              color: RetroColors.neonGreen,
              onTap: () {
                provider.duplicateFrame(project.id, frameIndex);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            _FrameMenuButton(
              label: 'CLEAR',
              icon: Icons.cleaning_services,
              color: RetroColors.orange,
              onTap: () {
                provider.clearFrame(project.id, frameIndex);
                Navigator.pop(ctx);
              },
            ),
            const SizedBox(height: 8),
            if (project.frames.length > 1)
              _FrameMenuButton(
                label: 'DELETE',
                icon: Icons.delete_outline,
                color: RetroColors.red,
                onTap: () {
                  provider.deleteFrame(project.id, frameIndex);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvas(
      BuildContext context,
      PixelProject project,
      PixelFrame currentFrame,
      int frameIdx,
      ProjectProvider provider) {
    final displayFrame = _isPreviewPlaying && project.frames.isNotEmpty
        ? project.frames[
            _previewFrameIndex % project.frames.length]
        : currentFrame;

    return Container(
      color: RetroColors.background,
      child: Center(
        child: InteractiveViewer(
          transformationController: _transformController,
          minScale: 0.5,
          maxScale: 8.0,
          boundaryMargin: const EdgeInsets.all(80),
          child: PixelCanvas(
            frame: displayFrame,
            cellSize: 20.0,
            showGrid: !_isPreviewPlaying,
            onTapCell: _isPreviewPlaying
                ? null
                : (x, y) {
                    if (provider.currentTool == DrawTool.fill) {
                      provider.fillArea(project.id, frameIdx, x, y);
                    } else {
                      provider.updatePixel(project.id, frameIdx, x, y);
                    }
                  },
            onDragCell: _isPreviewPlaying
                ? null
                : (x, y) {
                    if (provider.currentTool != DrawTool.fill) {
                      provider.updatePixel(project.id, frameIdx, x, y);
                    }
                  },
          ),
        ),
      ),
    );
  }

  Widget _buildToolBar(BuildContext context, ProjectProvider provider,
      PixelProject project, int frameIdx) {
    return Container(
      decoration: const BoxDecoration(
        color: RetroColors.surface,
        border: Border(
          top: BorderSide(color: RetroColors.dimGreen, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ToolButton(
            icon: Icons.edit,
            label: 'DRAW',
            color: RetroColors.neonGreen,
            isSelected: provider.currentTool == DrawTool.draw,
            onTap: () => provider.setTool(DrawTool.draw),
          ),
          _ToolButton(
            icon: Icons.remove_circle_outline,
            label: 'ERASE',
            color: RetroColors.red,
            isSelected: provider.currentTool == DrawTool.erase,
            onTap: () => provider.setTool(DrawTool.erase),
          ),
          _ToolButton(
            icon: Icons.format_color_fill,
            label: 'FILL',
            color: RetroColors.cyan,
            isSelected: provider.currentTool == DrawTool.fill,
            onTap: () => provider.setTool(DrawTool.fill),
          ),
          _ToolButton(
            icon: Icons.delete_sweep,
            label: 'CLEAR',
            color: RetroColors.orange,
            isSelected: false,
            onTap: () => _confirmClear(context, provider, project, frameIdx),
          ),
          // Palette toggle
          GestureDetector(
            onTap: () =>
                setState(() => _isPaletteExpanded = !_isPaletteExpanded),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 8),
              decoration: pixelBorder(RetroColors.magenta),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isPaletteExpanded
                        ? Icons.expand_more
                        : Icons.expand_less,
                    color: RetroColors.magenta,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 16,
                    height: 16,
                    color: provider.selectedColorIndex < ColorPalette.palette.length
                        ? ColorPalette.palette[provider.selectedColorIndex]
                        : RetroColors.darkGray,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, ProjectProvider provider,
      PixelProject project, int frameIdx) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          decoration: pixelBorderThick(RetroColors.red,
              bgColor: RetroColors.surface),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'CLEAR FRAME?',
                style: GoogleFonts.pressStart2p(
                    fontSize: 10, color: RetroColors.red),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: pixelBorder(RetroColors.neonGreen),
                      child: Text('NO',
                          style: GoogleFonts.pressStart2p(
                              fontSize: 10,
                              color: RetroColors.neonGreen)),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      provider.clearFrame(project.id, frameIdx);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: pixelBorder(RetroColors.red),
                      child: Text('YES',
                          style: GoogleFonts.pressStart2p(
                              fontSize: 10, color: RetroColors.red)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaletteSection(
      BuildContext context, ProjectProvider provider) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: _isPaletteExpanded
          ? Container(
              decoration: const BoxDecoration(
                color: RetroColors.surface,
                border: Border(
                  top: BorderSide(color: RetroColors.dimGreen, width: 1),
                ),
              ),
              constraints: const BoxConstraints(maxHeight: 160),
              child: SingleChildScrollView(
                child: ColorPaletteWidget(
                  selectedIndex: provider.selectedColorIndex,
                  onColorSelected: (index) {
                    provider.setColor(index);
                    if (provider.currentTool == DrawTool.erase) {
                      provider.setTool(DrawTool.draw);
                    }
                  },
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: isSelected
            ? BoxDecoration(
                color: color.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(
                      offset: const Offset(2, 0),
                      color: color,
                      blurRadius: 0),
                  BoxShadow(
                      offset: const Offset(-2, 0),
                      color: color,
                      blurRadius: 0),
                  BoxShadow(
                      offset: const Offset(0, 2),
                      color: color,
                      blurRadius: 0),
                  BoxShadow(
                      offset: const Offset(0, -2),
                      color: color,
                      blurRadius: 0),
                ],
              )
            : BoxDecoration(
                border: Border.all(
                    color: color.withValues(alpha: 0.3), width: 1),
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.pressStart2p(
                  fontSize: 6, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _FrameMenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _FrameMenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: pixelBorder(color),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.pressStart2p(
                  fontSize: 10, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
