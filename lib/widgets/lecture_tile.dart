import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/lesson.dart';

/// Lecture Tile Widget
/// Yellow left border, navy curved right side, unlock animation for locked items
class LectureTile extends StatefulWidget {
  final Lesson lesson;
  final VoidCallback onTap;

  const LectureTile({Key? key, required this.lesson, required this.onTap})
    : super(key: key);

  @override
  State<LectureTile> createState() => _LectureTileState();
}

class _LectureTileState extends State<LectureTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 8).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.lesson.isLocked) {
      // Shake animation for locked lessons
      _shakeController.forward().then((_) => _shakeController.reverse());
    } else {
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Semantics(
      label:
          '${widget.lesson.title}, ${widget.lesson.subtitle}, ${widget.lesson.durationMinutes} minutes, ${widget.lesson.isLocked
              ? "Locked"
              : widget.lesson.isCompleted
              ? "Completed"
              : widget.lesson.isInProgress
              ? "In progress"
              : "Available"}',
      button: true,
      enabled: !widget.lesson.isLocked,
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_shakeAnimation.value, 0),
            child: child,
          );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: const Border(
                  left: BorderSide(color: Color(0xFFFFF7C9), width: 6),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Navy curved right side
                  Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 60,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0B2B6A),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: Center(
                        child: widget.lesson.isLocked
                            ? const Icon(
                                Icons.lock_rounded,
                                color: Colors.white54,
                                size: 24,
                              )
                            : widget.lesson.isCompleted
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: Color(0xFF34C759),
                                size: 28,
                              )
                            : widget.lesson.isInProgress
                            ? Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF8A2B),
                                  shape: BoxShape.circle,
                                ),
                              )
                            : const Icon(
                                Icons.play_circle_outline_rounded,
                                color: Colors.white70,
                                size: 28,
                              ),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 75, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0B2B6A).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Lesson ${widget.lesson.lessonNumber}',
                                style: GoogleFonts.poppins(
                                  fontSize: 11 * textScaleFactor,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0B2B6A),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: Color(0xFF7D7D86),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${widget.lesson.durationMinutes} min',
                              style: GoogleFonts.poppins(
                                fontSize: 12 * textScaleFactor,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF7D7D86),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.lesson.title,
                          style: GoogleFonts.poppins(
                            fontSize: 16 * textScaleFactor,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0B2B6A),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.lesson.subtitle,
                          style: GoogleFonts.poppins(
                            fontSize: 13 * textScaleFactor,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF7D7D86),
                            height: 1.4,
                          ),
                        ),
                        if (widget.lesson.isInProgress) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: widget.lesson.progress,
                              backgroundColor: const Color(
                                0xFF0B2B6A,
                              ).withOpacity(0.1),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF7366FF),
                              ),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
