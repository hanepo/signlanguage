import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Hand Detector Service
/// Uses ML Kit Pose Detection to track hand/arm landmarks for sign language
/// Tracks 33 body landmarks including: wrists, elbows, shoulders
/// For detailed finger tracking, we'll add MediaPipe in next iteration
class HandDetectorService {
  final PoseDetector _poseDetector;
  bool _isProcessing = false;

  HandDetectorService()
      : _poseDetector = PoseDetector(
          options: PoseDetectorOptions(
            mode: PoseDetectionMode.stream,
            model: PoseDetectionModel.accurate,
          ),
        );

  /// Process a camera image and detect pose (including hands/arms)
  /// Returns list of detected poses
  Future<List<Pose>> detectPose(
      CameraImage image, InputImageRotation rotation) async {
    // Skip if already processing
    if (_isProcessing) return [];

    _isProcessing = true;

    try {
      // Convert CameraImage to InputImage using proper method
      final inputImage = _inputImageFromCameraImage(image, rotation);
      if (inputImage == null) {
        _isProcessing = false;
        return [];
      }

      // Detect pose
      final poses = await _poseDetector.processImage(inputImage);

      _isProcessing = false;
      return poses;
    } on PlatformException catch (e) {
      // Handle platform-specific errors (like IllegalArgumentException from closed camera images)
      if (e.code == 'InputImageConverterError') {
        // Camera image already closed - skip frame silently
        _isProcessing = false;
        return [];
      }
      debugPrint('Pose detection platform error: ${e.code} - ${e.message}');
      _isProcessing = false;
      return [];
    } catch (e) {
      debugPrint('Pose detection error: $e');
      _isProcessing = false;
      return [];
    }
  }

  /// Convert CameraImage to InputImage for ML Kit
  /// Properly handles YUV420/NV21 format from Android camera
  InputImage? _inputImageFromCameraImage(
      CameraImage image, InputImageRotation rotation) {
    // Get image format
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) {
      debugPrint('Unsupported format: ${image.format.raw}');
      return null;
    }

    // Build single metadata object for the entire image
    // Use the first plane's bytesPerRow as it contains the Y plane (luminance)
    final metadata = InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: rotation,
      format: format,
      bytesPerRow: image.planes[0].bytesPerRow,
    );

    // For Android, use NV21/YUV420 format - concatenate all planes
    if (image.format.group == ImageFormatGroup.nv21 ||
        image.format.group == ImageFormatGroup.yuv420) {
      final WriteBuffer allBytes = WriteBuffer();
      for (final plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      return InputImage.fromBytes(
        bytes: bytes,
        metadata: metadata,
      );
    }

    // Unsupported format
    debugPrint('Unsupported image format group: ${image.format.group}');
    return null;
  }

  /// Get rotation based on camera sensor orientation
  static InputImageRotation getImageRotation(
      CameraDescription camera, int sensorOrientation) {
    // For back camera
    if (camera.lensDirection == CameraLensDirection.back) {
      switch (sensorOrientation) {
        case 90:
          return InputImageRotation.rotation90deg;
        case 180:
          return InputImageRotation.rotation180deg;
        case 270:
          return InputImageRotation.rotation270deg;
        default:
          return InputImageRotation.rotation0deg;
      }
    }
    // For front camera (mirrored)
    else {
      switch (sensorOrientation) {
        case 90:
          return InputImageRotation.rotation270deg;
        case 180:
          return InputImageRotation.rotation180deg;
        case 270:
          return InputImageRotation.rotation90deg;
        default:
          return InputImageRotation.rotation0deg;
      }
    }
  }

  /// Extract key hand/arm landmark coordinates for sign language
  /// Returns map of landmark name -> {x, y, likelihood}
  static Map<String, Map<String, double>> extractHandArmLandmarks(Pose pose) {
    final landmarks = <String, Map<String, double>>{};

    // Extract relevant landmarks for sign language
    final relevantLandmarks = [
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.rightElbow,
      PoseLandmarkType.leftWrist,
      PoseLandmarkType.rightWrist,
      PoseLandmarkType.leftPinky,
      PoseLandmarkType.rightPinky,
      PoseLandmarkType.leftIndex,
      PoseLandmarkType.rightIndex,
      PoseLandmarkType.leftThumb,
      PoseLandmarkType.rightThumb,
    ];

    for (final type in relevantLandmarks) {
      final landmark = pose.landmarks[type];
      if (landmark != null) {
        landmarks[type.name] = {
          'x': landmark.x,
          'y': landmark.y,
          'likelihood': landmark.likelihood,
        };
      }
    }

    return landmarks;
  }

  /// Get all 33 pose landmarks as flat list [x1,y1,x2,y2,...]
  static List<double> extractAllLandmarkCoordinates(Pose pose) {
    final coords = <double>[];

    for (final type in PoseLandmarkType.values) {
      final landmark = pose.landmarks[type];
      if (landmark != null) {
        coords.add(landmark.x);
        coords.add(landmark.y);
      } else {
        coords.add(0.0);
        coords.add(0.0);
      }
    }

    return coords;
  }

  /// Dispose resources
  void dispose() {
    _poseDetector.close();
  }
}
