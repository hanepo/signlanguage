import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Feature Extractor for Sign Language Recognition
/// Extracts geometric features from hand/arm landmarks
/// Features include: distances, angles, positions, hand orientation
class FeatureExtractor {
  /// Extract all features from a detected pose
  /// Returns a feature map with normalized values [0.0 - 1.0]
  static Map<String, double> extractFeatures(Pose pose) {
    final features = <String, double>{};

    // Extract hand position features
    features.addAll(_extractHandPositions(pose));

    // Extract distance features
    features.addAll(_extractDistances(pose));

    // Extract angle features
    features.addAll(_extractAngles(pose));

    // Extract hand orientation
    features.addAll(_extractOrientation(pose));

    return features;
  }

  /// Extract hand positions relative to shoulders (normalized)
  static Map<String, double> _extractHandPositions(Pose pose) {
    final positions = <String, double>{};

    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];

    if (leftShoulder != null && rightShoulder != null) {
      // Shoulder width as reference distance
      final shoulderWidth = _distance(leftShoulder, rightShoulder);

      // Left hand position
      if (leftWrist != null) {
        positions['left_hand_x'] = (leftWrist.x - leftShoulder.x) / shoulderWidth;
        positions['left_hand_y'] = (leftWrist.y - leftShoulder.y) / shoulderWidth;
        positions['left_hand_height'] = leftWrist.y / leftShoulder.y; // Relative height
      }

      // Right hand position
      if (rightWrist != null) {
        positions['right_hand_x'] = (rightWrist.x - rightShoulder.x) / shoulderWidth;
        positions['right_hand_y'] = (rightWrist.y - rightShoulder.y) / shoulderWidth;
        positions['right_hand_height'] = rightWrist.y / rightShoulder.y;
      }
    }

    return positions;
  }

  /// Extract key distances between landmarks (normalized by shoulder width)
  static Map<String, double> _extractDistances(Pose pose) {
    final distances = <String, double>{};

    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];

    if (leftShoulder == null || rightShoulder == null) return distances;

    final shoulderWidth = _distance(leftShoulder, rightShoulder);

    // Left arm distances
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    if (leftElbow != null && leftWrist != null) {
      distances['left_forearm_length'] = _distance(leftElbow, leftWrist) / shoulderWidth;
      distances['left_hand_to_shoulder'] = _distance(leftWrist, leftShoulder) / shoulderWidth;
    }

    // Right arm distances
    final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];
    if (rightElbow != null && rightWrist != null) {
      distances['right_forearm_length'] = _distance(rightElbow, rightWrist) / shoulderWidth;
      distances['right_hand_to_shoulder'] = _distance(rightWrist, rightShoulder) / shoulderWidth;
    }

    // Hand separation (distance between wrists)
    if (leftWrist != null && rightWrist != null) {
      distances['hands_distance'] = _distance(leftWrist, rightWrist) / shoulderWidth;
    }

    // Finger to wrist distances (if available)
    final leftIndex = pose.landmarks[PoseLandmarkType.leftIndex];
    if (leftWrist != null && leftIndex != null) {
      distances['left_index_extension'] = _distance(leftWrist, leftIndex) / shoulderWidth;
    }

    final rightIndex = pose.landmarks[PoseLandmarkType.rightIndex];
    if (rightWrist != null && rightIndex != null) {
      distances['right_index_extension'] = _distance(rightWrist, rightIndex) / shoulderWidth;
    }

    return distances;
  }

  /// Extract arm and hand angles
  static Map<String, double> _extractAngles(Pose pose) {
    final angles = <String, double>{};

    // Left arm angle (shoulder -> elbow -> wrist)
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    if (leftShoulder != null && leftElbow != null && leftWrist != null) {
      angles['left_elbow_angle'] = _angle(leftShoulder, leftElbow, leftWrist);
    }

    // Right arm angle
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
    final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];
    if (rightShoulder != null && rightElbow != null && rightWrist != null) {
      angles['right_elbow_angle'] = _angle(rightShoulder, rightElbow, rightWrist);
    }

    return angles;
  }

  /// Extract hand orientation features
  static Map<String, double> _extractOrientation(Pose pose) {
    final orientation = <String, double>{};

    // Left hand orientation (using wrist and index finger)
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    final leftIndex = pose.landmarks[PoseLandmarkType.leftIndex];
    if (leftWrist != null && leftIndex != null) {
      final dx = leftIndex.x - leftWrist.x;
      final dy = leftIndex.y - leftWrist.y;
      orientation['left_hand_angle'] = (atan2(dy, dx) + pi) / (2 * pi); // Normalized [0-1]
    }

    // Right hand orientation
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];
    final rightIndex = pose.landmarks[PoseLandmarkType.rightIndex];
    if (rightWrist != null && rightIndex != null) {
      final dx = rightIndex.x - rightWrist.x;
      final dy = rightIndex.y - rightWrist.y;
      orientation['right_hand_angle'] = (atan2(dy, dx) + pi) / (2 * pi);
    }

    return orientation;
  }

  /// Calculate Euclidean distance between two landmarks
  static double _distance(PoseLandmark p1, PoseLandmark p2) {
    final dx = p1.x - p2.x;
    final dy = p1.y - p2.y;
    return sqrt(dx * dx + dy * dy);
  }

  /// Calculate angle at point B formed by points A-B-C (in normalized degrees 0-1)
  static double _angle(PoseLandmark a, PoseLandmark b, PoseLandmark c) {
    // Vector BA
    final bax = a.x - b.x;
    final bay = a.y - b.y;

    // Vector BC
    final bcx = c.x - b.x;
    final bcy = c.y - b.y;

    // Dot product
    final dot = bax * bcx + bay * bcy;

    // Magnitudes
    final magBA = sqrt(bax * bax + bay * bay);
    final magBC = sqrt(bcx * bcx + bcy * bcy);

    // Angle in radians
    if (magBA == 0 || magBC == 0) return 0.0;
    final cosAngle = dot / (magBA * magBC);
    final angleRad = acos(cosAngle.clamp(-1.0, 1.0));

    // Normalize to [0-1]
    return angleRad / pi;
  }

  /// Helper: Check if hand is raised above shoulder
  static bool isHandRaised(Pose pose, {required bool isLeft}) {
    final shoulder = pose.landmarks[
        isLeft ? PoseLandmarkType.leftShoulder : PoseLandmarkType.rightShoulder];
    final wrist = pose.landmarks[
        isLeft ? PoseLandmarkType.leftWrist : PoseLandmarkType.rightWrist];

    if (shoulder == null || wrist == null) return false;
    return wrist.y < shoulder.y; // Y increases downward in image coordinates
  }

  /// Helper: Check if hands are close together
  static bool areHandsTogether(Pose pose, {double threshold = 0.3}) {
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
    final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];

    if (leftWrist == null || rightWrist == null ||
        leftShoulder == null || rightShoulder == null) {
      return false;
    }

    final shoulderWidth = _distance(leftShoulder, rightShoulder);
    final handsDistance = _distance(leftWrist, rightWrist);

    return (handsDistance / shoulderWidth) < threshold;
  }

  /// Helper: Check if arm is extended (elbow angle > 150 degrees)
  static bool isArmExtended(Pose pose, {required bool isLeft}) {
    final shoulder = pose.landmarks[
        isLeft ? PoseLandmarkType.leftShoulder : PoseLandmarkType.rightShoulder];
    final elbow = pose.landmarks[
        isLeft ? PoseLandmarkType.leftElbow : PoseLandmarkType.rightElbow];
    final wrist = pose.landmarks[
        isLeft ? PoseLandmarkType.leftWrist : PoseLandmarkType.rightWrist];

    if (shoulder == null || elbow == null || wrist == null) return false;

    final elbowAngle = _angle(shoulder, elbow, wrist);
    return elbowAngle > 0.83; // ~150 degrees normalized (150/180)
  }
}
