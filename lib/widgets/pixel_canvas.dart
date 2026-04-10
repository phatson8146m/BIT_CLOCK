import 'package:flutter/material.dart';
import '../models/pixel_frame.dart';
import '../widgets/color_palette.dart';
import '../theme/retro_theme.dart';

class PixelCanvas extends StatelessWidget {
  final PixelFrame frame;
  final double cellSize;
  final bool showGrid;
  final void Function(int x, int y)? onTapCell;
  final void Function(int x, int y)? onDragCell;

  const PixelCanvas({
    super.key,
    required this.frame,
    required this.cellSize,
    this.showGrid = true,
    this.onTapCell,
    this.onDragCell,
  });

  @override
  Widget build(BuildContext context) {
    final totalWidth = frame.gridWidth * cellSize;
    final totalHeight = frame.gridHeight * cellSize;

    return SizedBox(
      width: totalWidth,
      height: totalHeight,
      child: GestureDetector(
        onTapDown: (details) => _handleTouch(details.localPosition),
        onPanUpdate: (details) =>
            _handleTouchDrag(details.localPosition),
        onPanEnd: (_) {},
        child: CustomPaint(
          size: Size(totalWidth, totalHeight),
          painter: PixelCanvasPainter(
            frame: frame,
            cellSize: cellSize,
            showGrid: showGrid,
          ),
        ),
      ),
    );
  }

  void _handleTouch(Offset pos) {
    if (onTapCell == null) return;
    final x = (pos.dx / cellSize).floor().clamp(0, frame.gridWidth - 1);
    final y = (pos.dy / cellSize).floor().clamp(0, frame.gridHeight - 1);
    onTapCell!(x, y);
  }

  void _handleTouchDrag(Offset pos) {
    if (onDragCell == null) return;
    final x = (pos.dx / cellSize).floor().clamp(0, frame.gridWidth - 1);
    final y = (pos.dy / cellSize).floor().clamp(0, frame.gridHeight - 1);
    onDragCell!(x, y);
  }
}

class PixelCanvasPainter extends CustomPainter {
  final PixelFrame frame;
  final double cellSize;
  final bool showGrid;

  PixelCanvasPainter({
    required this.frame,
    required this.cellSize,
    required this.showGrid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw checkerboard background (transparent indicator)
    _drawCheckerboard(canvas, size);

    // Draw pixels
    for (int y = 0; y < frame.gridHeight; y++) {
      for (int x = 0; x < frame.gridWidth; x++) {
        final colorIdx = frame.pixels[y][x];
        if (colorIdx == 0) continue; // transparent
        final color = ColorPalette.palette[
            colorIdx.clamp(0, ColorPalette.palette.length - 1)];
        if (color.a == 0) continue;
        final paint = Paint()..color = color;
        canvas.drawRect(
          Rect.fromLTWH(
              x * cellSize, y * cellSize, cellSize, cellSize),
          paint,
        );
      }
    }

    // Draw grid lines
    if (showGrid) {
      final gridPaint = Paint()
        ..color = RetroColors.gridLine
        ..strokeWidth = 0.5
        ..style = PaintingStyle.stroke;

      for (int x = 0; x <= frame.gridWidth; x++) {
        canvas.drawLine(
          Offset(x * cellSize, 0),
          Offset(x * cellSize, frame.gridHeight * cellSize),
          gridPaint,
        );
      }
      for (int y = 0; y <= frame.gridHeight; y++) {
        canvas.drawLine(
          Offset(0, y * cellSize),
          Offset(frame.gridWidth * cellSize, y * cellSize),
          gridPaint,
        );
      }
    }
  }

  void _drawCheckerboard(Canvas canvas, Size size) {
    const tileSize = 8.0;
    final paint1 = Paint()..color = const Color(0xFF1A1A1A);
    final paint2 = Paint()..color = const Color(0xFF222222);
    for (double y = 0; y < size.height; y += tileSize) {
      for (double x = 0; x < size.width; x += tileSize) {
        final isEven =
            ((x / tileSize).floor() + (y / tileSize).floor()) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x, y, tileSize, tileSize),
          isEven ? paint1 : paint2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant PixelCanvasPainter oldDelegate) {
    return true; // Always repaint for simplicity; can optimize later
  }
}

// Thumbnail version for frame list and project list
class PixelThumbnail extends StatelessWidget {
  final PixelFrame frame;
  final double size;
  final bool selected;

  const PixelThumbnail({
    super.key,
    required this.frame,
    this.size = 48,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final cellSize = size / frame.gridWidth;
    return Container(
      width: size,
      height: size,
      decoration: selected
          ? pixelBorder(RetroColors.cyan)
          : BoxDecoration(
              border: Border.all(color: RetroColors.darkGray, width: 1),
            ),
      child: CustomPaint(
        size: Size(size, size),
        painter: PixelCanvasPainter(
          frame: frame,
          cellSize: cellSize,
          showGrid: false,
        ),
      ),
    );
  }
}
