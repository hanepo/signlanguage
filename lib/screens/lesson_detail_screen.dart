import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/lesson.dart';
import '../models/bim_sign.dart';
import '../services/firebase_service.dart';

/// Lesson Detail Screen
/// Displays lesson content, BIM signs, and allows marking lesson as complete
class LessonDetailScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonDetailScreen({Key? key, required this.lesson}) : super(key: key);

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool _isCompleted = false;
  bool _isLoading = false;
  int _currentProgress = 0;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final progress = await _firebaseService.getLessonProgress(widget.lesson.id);
    if (progress != null && mounted) {
      setState(() {
        _isCompleted = progress.completed;
        _currentProgress = progress.progress;
      });
    }
  }

  Future<void> _markAsComplete() async {
    setState(() => _isLoading = true);

    try {
      await _firebaseService.completeLesson(widget.lesson.id, 100);
      if (mounted) {
        setState(() {
          _isCompleted = true;
          _currentProgress = 100;
          _isLoading = false;
        });
        _showSnackBar('Lesson completed! Great job!', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showSnackBar('Error completing lesson: $e', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2B6A),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.lesson.title,
          style: GoogleFonts.poppins(
            fontSize: 18 * textScaleFactor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header section with progress
            _buildHeaderSection(textScaleFactor),

            // Lesson content
            _buildLessonContent(textScaleFactor),

            // BIM Signs section
            _buildBimSignsSection(textScaleFactor),

            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(textScaleFactor),
    );
  }

  Widget _buildHeaderSection(double textScaleFactor) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B2B6A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unit tag
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.lesson.unit,
              style: GoogleFonts.poppins(
                fontSize: 12 * textScaleFactor,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Title
          Text(
            widget.lesson.title,
            style: GoogleFonts.poppins(
              fontSize: 24 * textScaleFactor,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle
          Text(
            widget.lesson.subtitle,
            style: GoogleFonts.poppins(
              fontSize: 14 * textScaleFactor,
              fontWeight: FontWeight.w400,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 16),

          // Duration and progress
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 18,
                color: Colors.white.withValues(alpha: 0.8),
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.lesson.durationMinutes} minutes',
                style: GoogleFonts.poppins(
                  fontSize: 13 * textScaleFactor,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(width: 20),
              if (_isCompleted)
                Row(
                  children: [
                    const Icon(Icons.check_circle, size: 18, color: Colors.greenAccent),
                    const SizedBox(width: 6),
                    Text(
                      'Completed',
                      style: GoogleFonts.poppins(
                        fontSize: 13 * textScaleFactor,
                        fontWeight: FontWeight.w600,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
            ],
          ),

          // Progress bar
          if (!_isCompleted && _currentProgress > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _currentProgress / 100,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$_currentProgress% complete',
              style: GoogleFonts.poppins(
                fontSize: 12 * textScaleFactor,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLessonContent(double textScaleFactor) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.description_outlined,
                color: const Color(0xFF0B2B6A),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Lesson Overview',
                style: GoogleFonts.poppins(
                  fontSize: 18 * textScaleFactor,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0B2B6A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            widget.lesson.description ?? 'Learn essential BIM signs and gestures in this lesson.',
            style: GoogleFonts.poppins(
              fontSize: 14 * textScaleFactor,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF4B5563),
              height: 1.6,
            ),
          ),

          // Category badge
          if (widget.lesson.category != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF7366FF).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 16,
                    color: const Color(0xFF7366FF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.lesson.category!.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 11 * textScaleFactor,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF7366FF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBimSignsSection(double textScaleFactor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(
                Icons.sign_language_rounded,
                color: const Color(0xFF0B2B6A),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'BIM Signs in This Lesson',
                style: GoogleFonts.poppins(
                  fontSize: 18 * textScaleFactor,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0B2B6A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Stream BIM signs filtered by category
        StreamBuilder<List<BimSign>>(
          stream: widget.lesson.category != null
              ? _firebaseService.getBimSignsByCategory(widget.lesson.category!)
              : _firebaseService.getBimSignsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final signs = snapshot.data ?? MockBimSigns.basicSigns.take(3).toList();

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: signs.length,
              itemBuilder: (context, index) {
                return _buildBimSignCard(signs[index], textScaleFactor);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildBimSignCard(BimSign sign, double textScaleFactor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF0B2B6A).withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFF7366FF).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.back_hand_rounded,
              color: const Color(0xFF7366FF),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sign.word,
                  style: GoogleFonts.poppins(
                    fontSize: 16 * textScaleFactor,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0B2B6A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sign.englishTranslation,
                  style: GoogleFonts.poppins(
                    fontSize: 13 * textScaleFactor,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF7366FF),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sign.description,
                  style: GoogleFonts.poppins(
                    fontSize: 12 * textScaleFactor,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF6B7280),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(double textScaleFactor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: _isCompleted || _isLoading ? null : _markAsComplete,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isCompleted ? Colors.green : const Color(0xFF0B2B6A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isCompleted ? 'Lesson Completed' : 'Mark as Complete',
                        style: GoogleFonts.poppins(
                          fontSize: 16 * textScaleFactor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
