import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/lesson.dart';
import '../widgets/lecture_tile.dart';
import '../services/firebase_service.dart';
import 'lesson_detail_screen.dart';

/// Lectures Screen
/// Displays Unit 1 header with description, vertical list of lecture tiles
class LecturesScreen extends StatelessWidget {
  const LecturesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return StreamBuilder<List<Lesson>>(
      stream: FirebaseService().getLessonsByUnit('Unit 1'),
      builder: (context, snapshot) {
        // Show loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text('Lectures'), centerTitle: false),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        // Use Firebase data or fallback
        final lectures = snapshot.data ?? MockLessons.getAllLectures();

        return Scaffold(
          appBar: AppBar(title: const Text('Lectures'), centerTitle: false),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    // Unit Header
                    _buildUnitHeader(context, textScaleFactor),
                    const SizedBox(height: 28),
                    // Lecture Tiles
                    ...lectures.map(
                      (lesson) => LectureTile(
                        lesson: lesson,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LessonDetailScreen(lesson: lesson),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Unit completion message
                    _buildCompletionMessage(context, textScaleFactor),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnitHeader(BuildContext context, double textScaleFactor) {
    return Semantics(
      label: 'Unit 1: Sign Language Fundamentals',
      header: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unit Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF7366FF).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'UNIT 1',
              style: GoogleFonts.poppins(
                fontSize: 12 * textScaleFactor,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF7366FF),
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Unit Title
          Text(
            'Sign Language Fundamentals',
            style: GoogleFonts.poppins(
              fontSize: 26 * textScaleFactor,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0B2B6A),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          // Unit Description
          Text(
            'Master the foundational concepts of sign language communication. '
            'Learn finger spelling, basic greetings, numbers, and common signs '
            'used in everyday conversations. Each lesson builds progressively '
            'to enhance your fluency and confidence.',
            style: GoogleFonts.poppins(
              fontSize: 14 * textScaleFactor,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF7D7D86),
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          // Progress Summary
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                size: 20,
                color: Color(0xFF34C759),
              ),
              const SizedBox(width: 8),
              Text(
                '1 of 5 lessons completed',
                style: GoogleFonts.poppins(
                  fontSize: 13 * textScaleFactor,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF34C759),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionMessage(BuildContext context, double textScaleFactor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7C9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFF8A2B).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFFFF8A2B),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Complete all lessons to unlock Unit 2',
              style: GoogleFonts.poppins(
                fontSize: 13 * textScaleFactor,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0B2B6A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
