import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/lesson.dart';
import 'dart:math' as math;

/// Hero Lesson Card Widget
/// Displays the current/next lesson with progress ring, micro-animation on START button
class HeroLessonCard extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onStart;

  const HeroLessonCard({Key? key, required this.lesson, required this.onStart})
    : super(key: key);

  @override
  State<HeroLessonCard> createState() => _HeroLessonCardState();
}

class _HeroLessonCardState extends State<HeroLessonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Semantics(
      label:
          'Hero lesson: ${widget.lesson.title}, ${(widget.lesson.progress * 100).toInt()}% complete',
      button: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0B2B6A), Color(0xFF1A3F8C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0B2B6A).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.lesson.unit,
                        style: GoogleFonts.poppins(
                          fontSize: 12 * textScaleFactor,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFFF8A2B),
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.lesson.title,
                        style: GoogleFonts.poppins(
                          fontSize: 20 * textScaleFactor,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.lesson.subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13 * textScaleFactor,
                          fontWeight: FontWeight.w400,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Progress Ring
                CustomPaint(
                  size: const Size(70, 70),
                  painter: ProgressRingPainter(
                    progress: widget.lesson.progress,
                    ringColor: const Color(0xFF7366FF),
                    backgroundColor: Colors.white24,
                    strokeWidth: 6,
                  ),
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: Center(
                      child: Text(
                        '${(widget.lesson.progress * 100).toInt()}%',
                        style: GoogleFonts.poppins(
                          fontSize: 16 * textScaleFactor,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: Colors.white70,
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.lesson.durationMinutes} min',
                  style: GoogleFonts.poppins(
                    fontSize: 13 * textScaleFactor,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                const Spacer(),
                // Animated START button
                ScaleTransition(
                  scale: _pulseAnimation,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.onStart,
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF8A2B),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF8A2B).withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          widget.lesson.isInProgress ? 'CONTINUE' : 'START',
                          style: GoogleFonts.poppins(
                            fontSize: 14 * textScaleFactor,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom Painter for Progress Ring
class ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color ringColor;
  final Color backgroundColor;
  final double strokeWidth;

  ProgressRingPainter({
    required this.progress,
    required this.ringColor,
    required this.backgroundColor,
    this.strokeWidth = 6,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
