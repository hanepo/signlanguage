import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/lesson.dart';
import '../widgets/hero_lesson_card.dart';
import '../services/firebase_service.dart';
import 'lesson_detail_screen.dart';

/// Home Screen
/// Displays: Greeting, hero lesson card, upcoming lessons horizontal list,
/// orange recap card, full-width CTA button
class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return StreamBuilder<List<Lesson>>(
      stream: FirebaseService().getLessonsStream(),
      builder: (context, snapshot) {
        // Show loading indicator while fetching data
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Show error if something went wrong
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Error loading lessons: ${snapshot.error}'),
            ),
          );
        }

        // Use Firebase data or fallback to mock data
        final lessons = snapshot.data ?? MockLessons.getUpcomingLessons();
        final isUsingFirebase = snapshot.data != null && snapshot.data!.isNotEmpty;
        final heroLesson = lessons.isNotEmpty ? lessons.first : MockLessons.getHeroLesson();
        final upcomingLessons = lessons.take(3).toList();

        // Debug: Print data source
        print('📊 Home Screen - Using ${isUsingFirebase ? 'FIREBASE' : 'MOCK'} data');
        print('📊 Lessons count: ${lessons.length}');

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // Debug indicator
                    if (!isUsingFirebase)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.orange, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Using demo data - Firebase not connected',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Greeting Section
                    _buildGreetingSection(context, textScaleFactor),
                    const SizedBox(height: 24),
                    // Hero Lesson Card
                    HeroLessonCard(
                      lesson: heroLesson,
                      onStart: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LessonDetailScreen(lesson: heroLesson),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    // Upcoming Lessons Section
                    _buildSectionHeader(
                      context,
                      'Upcoming Lessons',
                      textScaleFactor,
                    ),
                    const SizedBox(height: 16),
                    _buildUpcomingLessonsList(
                      context,
                      upcomingLessons,
                      textScaleFactor,
                    ),
                    const SizedBox(height: 32),
                    // Recap Card
                    _buildRecapCard(context, textScaleFactor),
                    const SizedBox(height: 32),
                    // Full-width CTA
                    _buildCTAButton(context, textScaleFactor),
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

  Widget _buildGreetingSection(BuildContext context, double textScaleFactor) {
    return Semantics(
      label: 'Welcome greeting',
      child: Row(
        children: [
          // Profile Avatar (creative UX touch)
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF7366FF), Color(0xFFFF8A2B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7366FF).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Center(
              child: Icon(Icons.person, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, Learner! 👋',
                  style: GoogleFonts.poppins(
                    fontSize: 24 * textScaleFactor,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B2B6A),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ready to learn today?',
                  style: GoogleFonts.poppins(
                    fontSize: 14 * textScaleFactor,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF7D7D86),
                  ),
                ),
              ],
            ),
          ),
          // Notification bell icon
          IconButton(
            onPressed: () {
              // TODO: Show notifications
              _showSnackBar(context, 'No new notifications');
            },
            icon: const Icon(
              Icons.notifications_outlined,
              color: Color(0xFF0B2B6A),
              size: 28,
            ),
            tooltip: 'Notifications',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    double textScaleFactor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18 * textScaleFactor,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0B2B6A),
          ),
        ),
        TextButton(
          onPressed: () {
            // TODO: Navigate to full lessons list
            _showSnackBar(context, 'View all lessons');
          },
          child: Text(
            'See All',
            style: GoogleFonts.poppins(
              fontSize: 14 * textScaleFactor,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF7366FF),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingLessonsList(
    BuildContext context,
    List<Lesson> lessons,
    double textScaleFactor,
  ) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: lessons.length,
        itemBuilder: (context, index) {
          final lesson = lessons[index];
          return Padding(
            padding: EdgeInsets.only(
              right: index < lessons.length - 1 ? 16 : 0,
            ),
            child: _buildUpcomingLessonCard(context, lesson, textScaleFactor),
          );
        },
      ),
    );
  }

  Widget _buildUpcomingLessonCard(
    BuildContext context,
    Lesson lesson,
    double textScaleFactor,
  ) {
    return Semantics(
      label:
          '${lesson.title}, ${lesson.subtitle}, ${lesson.durationMinutes} minutes',
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: lesson.isLocked
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LessonDetailScreen(lesson: lesson),
                    ),
                  );
                },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF0B2B6A).withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail placeholder
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B2B6A).withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      lesson.isLocked
                          ? Icons.lock_rounded
                          : Icons.play_circle_filled_rounded,
                      size: 40,
                      color: lesson.isLocked
                          ? const Color(0xFF7D7D86)
                          : const Color(0xFF7366FF),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.title,
                        style: GoogleFonts.poppins(
                          fontSize: 13 * textScaleFactor,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0B2B6A),
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 12,
                            color: Color(0xFF7D7D86),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${lesson.durationMinutes} min',
                            style: GoogleFonts.poppins(
                              fontSize: 11 * textScaleFactor,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF7D7D86),
                            ),
                          ),
                        ],
                      ),
                      if (lesson.isInProgress) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: lesson.progress,
                            backgroundColor: const Color(
                              0xFF0B2B6A,
                            ).withOpacity(0.1),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF7366FF),
                            ),
                            minHeight: 4,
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
    );
  }

  Widget _buildRecapCard(BuildContext context, double textScaleFactor) {
    return Semantics(
      label: 'Weekly recap: Review your progress',
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // TODO: Navigate to progress/recap screen
            _showSnackBar(context, 'Opening weekly recap');
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF8A2B), Color(0xFFFFB347)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF8A2B).withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Recap',
                        style: GoogleFonts.poppins(
                          fontSize: 18 * textScaleFactor,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Review your progress this week',
                        style: GoogleFonts.poppins(
                          fontSize: 13 * textScaleFactor,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCTAButton(BuildContext context, double textScaleFactor) {
    return Semantics(
      label: 'Explore learning resources',
      button: true,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            // TODO: Navigate to resources/explore screen
            _showSnackBar(context, 'Opening learning resources');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0B2B6A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 4,
            shadowColor: const Color(0xFF0B2B6A).withOpacity(0.4),
          ),
          child: Text(
            'Explore Learning Resources',
            style: GoogleFonts.poppins(
              fontSize: 16 * textScaleFactor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
