import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/project_provider.dart';
import '../widgets/pixel_canvas.dart';
import '../widgets/retro_clock.dart';
import '../theme/retro_theme.dart';
import '../models/pixel_project.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _animTimer;
  int _displayFrameIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startAnimation();
    });
  }

  @override
  void dispose() {
    _animTimer?.cancel();
    super.dispose();
  }

  void _startAnimation() {
    _animTimer?.cancel();
    final provider = context.read<ProjectProvider>();
    final project = provider.currentProject;
    if (project == null || project.frames.isEmpty) return;
    _animTimer = Timer.periodic(
      Duration(milliseconds: project.animationSpeedMs),
      (_) {
        if (!mounted) return;
        final prov = context.read<ProjectProvider>();
        final proj = prov.currentProject;
        if (proj == null || proj.frames.isEmpty) return;
        setState(() {
          _displayFrameIndex =
              (_displayFrameIndex + 1) % proj.frames.length;
        });
      },
    );
  }

  void _restartAnimation() {
    setState(() {
      _displayFrameIndex = 0;
    });
    _startAnimation();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProjectProvider>(
      builder: (context, provider, _) {
        final project = provider.currentProject;

        // Restart animation if project changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (project != null) {
            final frameCount = project.frames.length;
            if (_displayFrameIndex >= frameCount) {
              setState(() => _displayFrameIndex = 0);
            }
          }
        });

        return Scaffold(
          backgroundColor: RetroColors.background,
          body: SafeArea(
            child: Column(
              children: [
                // Top bar with clock
                _buildTopBar(context, project),

                // Main display area
                Expanded(
                  child: project == null
                      ? _buildNoSignal(context)
                      : _buildAnimationDisplay(context, project),
                ),

                // Bottom navigation bar
                _buildBottomBar(context, project, provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, PixelProject? project) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: RetroColors.background,
        border: Border(
          bottom: BorderSide(color: RetroColors.dimGreen, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // App title
          Text(
            'BIT\nCLOCK',
            style: GoogleFonts.pressStart2p(
              fontSize: 8,
              color: RetroColors.magenta,
              letterSpacing: 2,
              height: 1.5,
            ),
          ),

          // Clock
          const RetroClock(fontSize: 18),

          // Date
          RetroDate(
            date: DateTime.now(),
            fontSize: 6,
            color: RetroColors.dimCyan,
          ),
        ],
      ),
    );
  }

  Widget _buildNoSignal(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Scanline decoration
          _buildScanlines(),
          const SizedBox(height: 32),
          Text(
            'NO SIGNAL',
            style: GoogleFonts.pressStart2p(
              fontSize: 20,
              color: RetroColors.red,
              letterSpacing: 4,
              shadows: [
                Shadow(
                  color: RetroColors.red.withValues(alpha: 0.8),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'INSERT COIN',
            style: GoogleFonts.pressStart2p(
              fontSize: 12,
              color: RetroColors.yellow,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'TO CONTINUE',
            style: GoogleFonts.pressStart2p(
              fontSize: 12,
              color: RetroColors.yellow,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 40),
          GestureDetector(
            onTap: () => Navigator.pushNamed(context, '/projects'),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: pixelBorder(RetroColors.neonGreen),
              child: Text(
                'CREATE PROJECT',
                style: GoogleFonts.pressStart2p(
                  fontSize: 10,
                  color: RetroColors.neonGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanlines() {
    return SizedBox(
      width: 200,
      height: 120,
      child: CustomPaint(
        painter: _ScanlinePainter(),
      ),
    );
  }

  Widget _buildAnimationDisplay(
      BuildContext context, PixelProject project) {
    if (project.frames.isEmpty) {
      return const Center(child: Text('NO FRAMES'));
    }

    final frameIdx =
        _displayFrameIndex.clamp(0, project.frames.length - 1);
    final frame = project.frames[frameIdx];

    return Column(
      children: [
        // Project name
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            project.name.toUpperCase(),
            style: GoogleFonts.pressStart2p(
              fontSize: 8,
              color: RetroColors.cyan,
              letterSpacing: 2,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),

        // Animation display - fills available space
        Expanded(
          child: Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final maxW = constraints.maxWidth - 32;
                final maxH = constraints.maxHeight - 16;
                final cellW = maxW / project.gridWidth;
                final cellH = maxH / project.gridHeight;
                final cellSize =
                    cellW < cellH ? cellW : cellH;
                return Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color:
                            RetroColors.cyan.withValues(alpha: 0.15),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: PixelCanvas(
                    frame: frame,
                    cellSize: cellSize,
                    showGrid: false,
                  ),
                );
              },
            ),
          ),
        ),

        // Frame counter
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'FRAME ${frameIdx + 1}/${project.frames.length}',
            style: GoogleFonts.pressStart2p(
              fontSize: 7,
              color: RetroColors.darkGray,
              letterSpacing: 1,
            ),
          ),
        ),

        // Speed control
        _buildSpeedControl(context, project),
      ],
    );
  }

  Widget _buildSpeedControl(BuildContext context, PixelProject project) {
    final provider = context.read<ProjectProvider>();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'SPD:',
            style: GoogleFonts.pressStart2p(
                fontSize: 7, color: RetroColors.darkGray),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              provider.setAnimationSpeed(
                  project.id, project.animationSpeedMs + 100);
              _restartAnimation();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: pixelBorder(RetroColors.dimGreen),
              child: Text('-',
                  style: GoogleFonts.pressStart2p(
                      fontSize: 10, color: RetroColors.neonGreen)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${project.animationSpeedMs}ms',
            style: GoogleFonts.pressStart2p(
                fontSize: 7, color: RetroColors.lightGray),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              provider.setAnimationSpeed(
                  project.id, project.animationSpeedMs - 100);
              _restartAnimation();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: pixelBorder(RetroColors.dimGreen),
              child: Text('+',
                  style: GoogleFonts.pressStart2p(
                      fontSize: 10, color: RetroColors.neonGreen)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, PixelProject? project,
      ProjectProvider provider) {
    return Container(
      decoration: const BoxDecoration(
        color: RetroColors.surface,
        border: Border(
          top: BorderSide(color: RetroColors.dimGreen, width: 1),
        ),
      ),
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavButton(
            label: 'PROJECTS',
            icon: Icons.grid_view,
            color: RetroColors.cyan,
            onTap: () async {
              await Navigator.pushNamed(context, '/projects');
              _restartAnimation();
            },
          ),
          _NavButton(
            label: 'EDITOR',
            icon: Icons.edit,
            color: RetroColors.neonGreen,
            onTap: project == null
                ? null
                : () async {
                    await Navigator.pushNamed(context, '/editor');
                    _restartAnimation();
                  },
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _NavButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    final c = active ? color : RetroColors.darkGray;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: pixelBorder(c),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: c, size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.pressStart2p(
                fontSize: 8,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Static noise effect
    final noisePaint = Paint()..color = RetroColors.dimGreen.withValues(alpha: 0.3);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(
        Rect.fromLTWH(0, y, size.width, 1),
        noisePaint,
      );
    }

    // Border
    final borderPaint = Paint()
      ..color = RetroColors.dimGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height), borderPaint);

    // Text-like noise
    final textPaint = Paint()
      ..color = RetroColors.neonGreen.withValues(alpha: 0.2);
    for (int i = 0; i < 20; i++) {
      final x = (i * 47) % size.width;
      final y = (i * 31) % size.height;
      canvas.drawRect(Rect.fromLTWH(x, y, 8, 2), textPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
