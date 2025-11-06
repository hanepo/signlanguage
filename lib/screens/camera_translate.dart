import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../services/hand_detector_service.dart';
import '../services/sign_classifier.dart';
import 'dart:async';

class CameraTranslateScreen extends StatefulWidget {
  const CameraTranslateScreen({Key? key}) : super(key: key);

  @override
  State<CameraTranslateScreen> createState() => _CameraTranslateScreenState();
}

class _CameraTranslateScreenState extends State<CameraTranslateScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraInitialized = false;
  bool _isCameraPermissionGranted = false;
  int _frameCount = 0;
  double _fps = 0.0;
  DateTime? _lastFrameTime;
  bool _isProcessing = false;

  // Hand/Pose detection
  HandDetectorService? _handDetector;
  List<Pose> _detectedPoses = [];
  int _landmarkCount = 0;

  // Sign recognition
  SignRecognitionResult? _currentSign;
  final List<Pose> _recentPoses = []; // For temporal smoothing
  static const int _maxRecentPoses = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _handDetector = HandDetectorService();
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _handDetector?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      controller.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() => _isCameraPermissionGranted = false);
      return;
    }

    setState(() => _isCameraPermissionGranted = true);

    _cameras = await availableCameras();
    if (_cameras == null || _cameras!.isEmpty) return;

    final frontCamera = _cameras!.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => _cameras!.first,
    );

    _cameraController = CameraController(
      frontCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await _cameraController!.initialize();
      _cameraController!
          .startImageStream((image) => _processCameraImage(image));

      if (mounted) setState(() => _isCameraInitialized = true);
    } catch (e) {
      debugPrint('Camera error: $e');
    }
  }

  void _processCameraImage(CameraImage image) async {
    if (_isProcessing || _handDetector == null) return;

    // Throttle to max 5 FPS (200ms between frames) to prevent camera image errors
    final now = DateTime.now();
    if (_lastFrameTime != null) {
      final diff = now.difference(_lastFrameTime!).inMilliseconds;
      if (diff < 200) {
        // Skip this frame - too soon
        return;
      }
      if (diff > 0) _fps = 1000.0 / diff;
    }

    _isProcessing = true;
    _lastFrameTime = now;
    _frameCount++;

    // Detect pose/hand landmarks
    try {
      final rotation = HandDetectorService.getImageRotation(
        _cameraController!.description,
        _cameraController!.description.sensorOrientation,
      );

      final poses = await _handDetector!.detectPose(image, rotation);

      if (mounted) {
        setState(() {
          _detectedPoses = poses;
          _landmarkCount = poses.isNotEmpty ? poses.first.landmarks.length : 0;

          // Add pose to recent history for temporal smoothing
          if (poses.isNotEmpty) {
            print('👋 Pose detected! Landmarks: ${poses.first.landmarks.length}');
            _recentPoses.add(poses.first);
            if (_recentPoses.length > _maxRecentPoses) {
              _recentPoses.removeAt(0);
            }

            // Classify sign with smoothing (requires 3 consecutive frames)
            final previousSign = _currentSign;
            _currentSign = SignClassifier.classifyWithSmoothing(
              _recentPoses,
              requiredConsecutiveFrames: 3,
            );

            // Log when a new sign is recognized
            if (_currentSign != null && _currentSign != previousSign) {
              print('🤟 Sign recognized: ${_currentSign!.sign} (${(_currentSign!.confidence * 100).toStringAsFixed(0)}% confidence)');
            }
          } else {
            // No pose detected, clear history
            _recentPoses.clear();
            _currentSign = null;
          }
        });
      }
    } catch (e) {
      debugPrint('Pose detection error: $e');
    }

    Future.delayed(
        const Duration(milliseconds: 100), () => _isProcessing = false);
  }

  Future<void> _flipCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    final currentLens = _cameraController!.description.lensDirection;
    final newCamera = _cameras!.firstWhere(
      (camera) => camera.lensDirection != currentLens,
      orElse: () => _cameras!.first,
    );

    await _cameraController?.dispose();
    _cameraController = CameraController(
      newCamera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await _cameraController!.initialize();
      _cameraController!.startImageStream(_processCameraImage);
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Flip error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B2B6A),
      body: SafeArea(
        child: Stack(
          children: [
            if (_isCameraInitialized && _cameraController != null)
              Positioned.fill(child: CameraPreview(_cameraController!))
            else if (!_isCameraPermissionGranted)
              _buildPermissionDenied()
            else
              _buildLoading(),
            // Pose landmark overlay
            if (_isCameraInitialized && _detectedPoses.isNotEmpty)
              Positioned.fill(
                child: CustomPaint(
                  painter: PosePainter(
                    poses: _detectedPoses,
                    imageSize: _cameraController!.value.previewSize!,
                  ),
                ),
              ),
            // Sign recognition overlay
            if (_currentSign != null && _currentSign!.isConfident)
              Positioned(
                top: 80,
                left: 20,
                right: 20,
                child: _buildTranslationCard(),
              ),
            if (_isCameraInitialized)
              Positioned(
                top: 20,
                right: 20,
                child: _buildDebugOverlay(),
              ),
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: _buildControls(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt_outlined,
                size: 80, color: Colors.white54),
            const SizedBox(height: 20),
            Text(
              'Camera Permission Required',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'This app needs camera access to detect sign language gestures.',
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => openAppSettings(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7366FF),
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                'Open Settings',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            'Initializing Camera...',
            style: GoogleFonts.poppins(fontSize: 16, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildTranslationCard() {
    if (_currentSign == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF7366FF).withValues(alpha: 0.95),
            const Color(0xFF5E4FDB).withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7366FF).withValues(alpha: 0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.translate, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text(
                'Detected Sign',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.white70,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _currentSign!.sign.word,
            style: GoogleFonts.poppins(
              fontSize: 28,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _currentSign!.sign.englishTranslation,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _currentSign!.sign.category.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _currentSign!.isConfident
                      ? const Color(0xFF00FF00).withValues(alpha: 0.3)
                      : Colors.orange.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _currentSign!.isConfident
                          ? Icons.check_circle
                          : Icons.info,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${(_currentSign!.confidence * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDebugOverlay() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FPS: ${_fps.toStringAsFixed(1)}',
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
          ),
          Text(
            'Frames: $_frameCount',
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
          ),
          if (_cameraController != null)
            Text(
              'Res: ${_cameraController!.value.previewSize?.width.toInt()}x'
              '${_cameraController!.value.previewSize?.height.toInt()}',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.white),
            ),
          if (_landmarkCount > 0)
            Text(
              'Landmarks: $_landmarkCount',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF00FF00),
                fontWeight: FontWeight.w600,
              ),
            ),
          if (_detectedPoses.isNotEmpty)
            Text(
              '✅ Pose Detected',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF00FF00),
                fontWeight: FontWeight.w600,
              ),
            ),
          if (_currentSign != null)
            Text(
              '🤟 ${_currentSign!.sign.word}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFFFFD700),
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildControlButton(
            icon: Icons.flip_camera_android,
            label: 'Flip',
            onPressed: _flipCamera,
          ),
          _buildControlButton(
            icon: Icons.settings,
            label: 'Settings',
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 28),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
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

/// Custom Painter to draw pose landmarks on camera preview
class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size imageSize;

  PosePainter({required this.poses, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    if (poses.isEmpty) return;

    final pose = poses.first;

    // Paint for landmarks
    final landmarkPaint = Paint()
      ..color = const Color(0xFF00FF00).withValues(alpha: 0.8)
      ..strokeWidth = 4
      ..style = PaintingStyle.fill;

    // Paint for connections
    final connectionPaint = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Calculate scaling factors
    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    // Draw hand/arm connections (key landmarks for sign language)
    final connections = [
      // Right arm
      [PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow],
      [PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist],
      [PoseLandmarkType.rightWrist, PoseLandmarkType.rightIndex],
      [PoseLandmarkType.rightWrist, PoseLandmarkType.rightPinky],
      [PoseLandmarkType.rightWrist, PoseLandmarkType.rightThumb],
      // Left arm
      [PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow],
      [PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist],
      [PoseLandmarkType.leftWrist, PoseLandmarkType.leftIndex],
      [PoseLandmarkType.leftWrist, PoseLandmarkType.leftPinky],
      [PoseLandmarkType.leftWrist, PoseLandmarkType.leftThumb],
    ];

    // Draw connections
    for (final connection in connections) {
      final point1 = pose.landmarks[connection[0]];
      final point2 = pose.landmarks[connection[1]];

      if (point1 != null && point2 != null) {
        canvas.drawLine(
          Offset(point1.x * scaleX, point1.y * scaleY),
          Offset(point2.x * scaleX, point2.y * scaleY),
          connectionPaint,
        );
      }
    }

    // Draw landmark points (focus on hands/arms)
    final handArmLandmarks = [
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightElbow,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.rightWrist,
      PoseLandmarkType.leftWrist,
      PoseLandmarkType.rightIndex,
      PoseLandmarkType.leftIndex,
      PoseLandmarkType.rightPinky,
      PoseLandmarkType.leftPinky,
      PoseLandmarkType.rightThumb,
      PoseLandmarkType.leftThumb,
    ];

    for (final type in handArmLandmarks) {
      final landmark = pose.landmarks[type];
      if (landmark != null) {
        final x = landmark.x * scaleX;
        final y = landmark.y * scaleY;

        // Draw larger circles for wrists and fingers
        final isWristOrFinger = type == PoseLandmarkType.rightWrist ||
            type == PoseLandmarkType.leftWrist ||
            type == PoseLandmarkType.rightIndex ||
            type == PoseLandmarkType.leftIndex ||
            type == PoseLandmarkType.rightPinky ||
            type == PoseLandmarkType.leftPinky ||
            type == PoseLandmarkType.rightThumb ||
            type == PoseLandmarkType.leftThumb;

        canvas.drawCircle(
          Offset(x, y),
          isWristOrFinger ? 8.0 : 6.0,
          landmarkPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PosePainter oldDelegate) {
    return oldDelegate.poses != poses || oldDelegate.imageSize != imageSize;
  }
}
