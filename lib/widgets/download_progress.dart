// lib/widgets/download_progress.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';

class DownloadProgressWidget extends StatelessWidget {
  final double progress;
  final String speed;
  final String title;
  final String format;

  const DownloadProgressWidget({
    super.key,
    required this.progress,
    required this.speed,
    required this.title,
    required this.format,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progress * 100).toInt();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF13131A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF2A2A3A)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status row
            Row(
              children: [
                _PulsingDot(),
                const SizedBox(width: 8),
                Text('DOWNLOADING',
                  style: GoogleFonts.dmMono(
                    fontSize: 10, letterSpacing: 2,
                    color: const Color(0xFF6B6B85),
                  )),
                const Spacer(),
                if (speed.isNotEmpty)
                  Text(speed,
                    style: GoogleFonts.dmMono(
                      fontSize: 11, color: const Color(0xFF6B6B85),
                    )),
              ],
            ),
            const SizedBox(height: 14),

            // Big percentage
            Text('$pct%',
              style: GoogleFonts.syne(
                fontSize: 42, fontWeight: FontWeight.w800, color: Colors.white,
              )),
            const SizedBox(height: 12),

            // Progress bar
            LinearPercentIndicator(
              percent: progress.clamp(0.0, 1.0),
              lineHeight: 6,
              padding: EdgeInsets.zero,
              backgroundColor: const Color(0xFF1C1C27),
              linearGradient: const LinearGradient(
                colors: [Color(0xFFFF3D3D), Color(0xFFFF7043)],
              ),
              barRadius: const Radius.circular(999),
              animation: false,
            ),
            const SizedBox(height: 14),

            // File info
            Text(
              title.length > 48 ? '${title.substring(0, 47)}…' : title,
              style: GoogleFonts.dmMono(
                fontSize: 12, color: Colors.white, height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(format,
              style: GoogleFonts.dmMono(
                fontSize: 11, color: const Color(0xFF6B6B85),
              )),
          ],
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _anim = Tween(begin: 0.3, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 7, height: 7,
        decoration: const BoxDecoration(
          color: Color(0xFFFF3D3D),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
