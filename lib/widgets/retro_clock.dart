import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/retro_theme.dart';

class RetroClock extends StatefulWidget {
  final double fontSize;
  final Color color;
  final bool showSeconds;

  const RetroClock({
    super.key,
    this.fontSize = 24,
    this.color = RetroColors.neonGreen,
    this.showSeconds = true,
  });

  @override
  State<RetroClock> createState() => _RetroClockState();
}

class _RetroClockState extends State<RetroClock> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _pad(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final h = _pad(_now.hour);
    final m = _pad(_now.minute);
    final s = _pad(_now.second);
    final timeStr =
        widget.showSeconds ? '$h:$m:$s' : '$h:$m';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: RetroColors.background,
        boxShadow: [
          BoxShadow(
            color: widget.color.withValues(alpha: 0.3),
            blurRadius: 20,
            spreadRadius: 2,
          ),
          BoxShadow(
            offset: const Offset(2, 0),
            color: widget.color.withValues(alpha: 0.6),
            blurRadius: 0,
          ),
          BoxShadow(
            offset: const Offset(-2, 0),
            color: widget.color.withValues(alpha: 0.6),
            blurRadius: 0,
          ),
          BoxShadow(
            offset: const Offset(0, 2),
            color: widget.color.withValues(alpha: 0.6),
            blurRadius: 0,
          ),
          BoxShadow(
            offset: const Offset(0, -2),
            color: widget.color.withValues(alpha: 0.6),
            blurRadius: 0,
          ),
        ],
      ),
      child: Text(
        timeStr,
        style: GoogleFonts.pressStart2p(
          fontSize: widget.fontSize,
          color: widget.color,
          letterSpacing: 4,
          shadows: [
            Shadow(
              color: widget.color.withValues(alpha: 0.9),
              blurRadius: 10,
              offset: const Offset(0, 0),
            ),
            Shadow(
              color: widget.color.withValues(alpha: 0.5),
              blurRadius: 24,
              offset: const Offset(0, 0),
            ),
            Shadow(
              color: widget.color.withValues(alpha: 0.2),
              blurRadius: 40,
              offset: const Offset(0, 0),
            ),
          ],
        ),
      ),
    );
  }
}

class RetroDate extends StatelessWidget {
  final DateTime date;
  final double fontSize;
  final Color color;

  const RetroDate({
    super.key,
    required this.date,
    this.fontSize = 8,
    this.color = RetroColors.dimCyan,
  });

  static const List<String> _days = [
    'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'
  ];
  static const List<String> _months = [
    'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
    'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'
  ];

  @override
  Widget build(BuildContext context) {
    final dayName = _days[(date.weekday - 1).clamp(0, 6)];
    final monthName = _months[(date.month - 1).clamp(0, 11)];
    final dateStr =
        '$dayName ${date.day.toString().padLeft(2, '0')} $monthName ${date.year}';
    return Text(
      dateStr,
      style: GoogleFonts.pressStart2p(
        fontSize: fontSize,
        color: color,
        letterSpacing: 1,
      ),
    );
  }
}
