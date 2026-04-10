import 'package:flutter/material.dart';
import '../theme/retro_theme.dart';

class ColorPalette {
  static const List<Color> palette = [
    Colors.transparent,
    Color(0xFF000000), // black
    Color(0xFF1D2B53), // dark navy
    Color(0xFF7E2553), // dark purple
    Color(0xFF008751), // dark green
    Color(0xFFAB5236), // brown
    Color(0xFF5F574F), // dark gray
    Color(0xFFC2C3C7), // light gray
    Color(0xFFFFF1E8), // white
    Color(0xFFFF004D), // red
    Color(0xFFFFA300), // orange
    Color(0xFFFFEC27), // yellow
    Color(0xFF00E436), // green
    Color(0xFF29ADFF), // blue
    Color(0xFF83769C), // lavender
    Color(0xFFFF77A8), // pink
    Color(0xFFFFCCAA), // peach
    Color(0xFFFF0000), // pure red
    Color(0xFF00FFFF), // cyan
    Color(0xFFFF00FF), // magenta
    Color(0xFF39FF14), // neon green
    Color(0xFFFF6600), // neon orange
    Color(0xFF0066FF), // bright blue
    Color(0xFFFFFF00), // pure yellow
    Color(0xFF9900FF), // purple
    Color(0xFF00FF99), // mint
    Color(0xFFFF3399), // hot pink
    Color(0xFF663300), // dark brown
    Color(0xFF336600), // olive green
    Color(0xFF003366), // midnight blue
    Color(0xFFCC9900), // gold
    Color(0xFFFFFFFF), // pure white
  ];
}

class ColorPaletteWidget extends StatelessWidget {
  final int selectedIndex;
  final void Function(int index) onColorSelected;

  const ColorPaletteWidget({
    super.key,
    required this.selectedIndex,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RetroColors.surface,
      padding: const EdgeInsets.all(6),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 1,
        ),
        itemCount: ColorPalette.palette.length,
        itemBuilder: (context, index) {
          final color = ColorPalette.palette[index];
          final isSelected = index == selectedIndex;
          return GestureDetector(
            onTap: () => onColorSelected(index),
            child: Container(
              decoration: isSelected
                  ? pixelBorder(RetroColors.neonGreen,
                      bgColor: color.a == 0
                          ? const Color(0xFF0D0D0D)
                          : color)
                  : BoxDecoration(
                      color: color.a == 0
                          ? const Color(0xFF0D0D0D)
                          : color,
                      border: Border.all(
                          color: RetroColors.darkGray, width: 1),
                    ),
              child: color.a == 0
                  ? CustomPaint(painter: _TransparentPatternPainter())
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _TransparentPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()..color = const Color(0xFF888888);
    final paint2 = Paint()..color = const Color(0xFFCCCCCC);
    const tileSize = 4.0;
    for (double y = 0; y < size.height; y += tileSize) {
      for (double x = 0; x < size.width; x += tileSize) {
        final isEven = ((x / tileSize).floor() + (y / tileSize).floor()) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x, y, tileSize, tileSize),
          isEven ? paint1 : paint2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
