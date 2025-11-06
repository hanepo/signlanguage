import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../models/bim_sign.dart';
import 'feature_extractor.dart';

/// Sign Language Classifier using Decision Tree approach
/// Classifies BIM signs based on hand/arm pose features
class SignClassifier {
  // Confidence threshold for sign recognition
  static const double confidenceThreshold = 0.7;

  /// Classification result
  static SignRecognitionResult? classifySign(Pose pose) {
    // Extract features from pose
    final features = FeatureExtractor.extractFeatures(pose);

    // Get all basic helper checks
    final leftHandRaised = FeatureExtractor.isHandRaised(pose, isLeft: true);
    final rightHandRaised = FeatureExtractor.isHandRaised(pose, isLeft: false);
    final handsTogether = FeatureExtractor.areHandsTogether(pose);
    final rightArmExtended = FeatureExtractor.isArmExtended(pose, isLeft: false);

    // Decision Tree Rules for 10 basic BIM signs
    // Each rule returns (signId, confidence)

    // Rule 1: SALAM (Hello) - Right hand raised, palm forward
    if (rightHandRaised && rightArmExtended) {
      final rightHandHeight = features['right_hand_height'] ?? 0.0;
      if (rightHandHeight < 0.85) { // Hand above shoulder
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_002')!,
          confidence: 0.85,
          features: features,
        );
      }
    }

    // Rule 2: TERIMA KASIH (Thank You) - Right hand near face/chin area
    if (rightHandRaised) {
      final rightHandX = features['right_hand_x'] ?? 0.0;
      final rightHandY = features['right_hand_y'] ?? 0.0;
      // Hand near face (negative Y means above shoulder, close to center X)
      if (rightHandY < -0.3 && rightHandX.abs() < 0.5) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_001')!,
          confidence: 0.80,
          features: features,
        );
      }
    }

    // Rule 3: TOLONG (Help/Please) - Both hands together at chest
    if (handsTogether) {
      final leftHandHeight = features['left_hand_height'] ?? 1.0;
      final rightHandHeight = features['right_hand_height'] ?? 1.0;
      // Both hands at chest level (slightly below shoulders)
      if (leftHandHeight > 0.9 && leftHandHeight < 1.2 &&
          rightHandHeight > 0.9 && rightHandHeight < 1.2) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_005')!,
          confidence: 0.82,
          features: features,
        );
      }
    }

    // Rule 4: SAYA (I/Me) - Right hand pointing to self
    if (!rightHandRaised && !leftHandRaised) {
      final rightHandX = features['right_hand_x'] ?? 0.0;
      final rightIndexExtension = features['right_index_extension'] ?? 0.0;
      // Hand near chest, index finger extended
      if (rightHandX.abs() < 0.3 && rightIndexExtension > 0.1) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_008')!,
          confidence: 0.78,
          features: features,
        );
      }
    }

    // Rule 5: AWAK (You) - Right hand pointing forward
    if (rightArmExtended) {
      final rightHandX = features['right_hand_x'] ?? 0.0;
      final rightIndexExtension = features['right_index_extension'] ?? 0.0;
      // Hand extended forward, index pointing
      if (rightHandX > 0.5 && rightIndexExtension > 0.1) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_009')!,
          confidence: 0.75,
          features: features,
        );
      }
    }

    // Rule 6: FAHAM (Understand) - Hand near head/temple
    if (rightHandRaised) {
      final rightHandX = features['right_hand_x'] ?? 0.0;
      final rightHandY = features['right_hand_y'] ?? 0.0;
      // Hand at head level, to the side
      if (rightHandY < -0.5 && rightHandX > 0.2) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_010')!,
          confidence: 0.76,
          features: features,
        );
      }
    }

    // Rule 7: YA (Yes) - Fist nodding motion (simplified: hand at chest, not extended)
    if (!rightHandRaised && !rightArmExtended) {
      final rightElbowAngle = features['right_elbow_angle'] ?? 0.0;
      final rightHandHeight = features['right_hand_height'] ?? 1.0;
      // Bent elbow, hand at chest level
      if (rightElbowAngle < 0.7 && rightHandHeight > 1.0 && rightHandHeight < 1.3) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_003')!,
          confidence: 0.72,
          features: features,
        );
      }
    }

    // Rule 8: TIDAK (No) - Hand waving side to side (simplified: hand at chest, extended to side)
    final rightHandX = features['right_hand_x'] ?? 0.0;
    final rightHandY = features['right_hand_y'] ?? 0.0;
    if (rightHandX.abs() > 0.4 && rightHandY > -0.2 && rightHandY < 0.3) {
      return SignRecognitionResult(
        sign: MockBimSigns.getSignById('bim_004')!,
        confidence: 0.70,
        features: features,
      );
    }

    // Rule 9: MAAF (Sorry) - Hand circling over heart (simplified: hand at chest center)
    if (!rightHandRaised) {
      final rightHandX = features['right_hand_x'] ?? 0.0;
      final rightHandY = features['right_hand_y'] ?? 0.0;
      final leftHandX = features['left_hand_x'] ?? 0.0;
      // Right hand at chest center
      if (rightHandX.abs() < 0.2 && rightHandY > 0.0 && rightHandY < 0.4) {
        // Make sure left hand is not in similar position (to distinguish from "Tolong")
        if (leftHandX.abs() > 0.3 || handsTogether == false) {
          return SignRecognitionResult(
            sign: MockBimSigns.getSignById('bim_006')!,
            confidence: 0.71,
            features: features,
          );
        }
      }
    }

    // Rule 10: NAMA (Name) - Index fingers tapping together (simplified: both hands at center)
    if (handsTogether) {
      final leftIndexExtension = features['left_index_extension'] ?? 0.0;
      final rightIndexExtension = features['right_index_extension'] ?? 0.0;
      // Both index fingers extended
      if (leftIndexExtension > 0.08 && rightIndexExtension > 0.08) {
        return SignRecognitionResult(
          sign: MockBimSigns.getSignById('bim_007')!,
          confidence: 0.73,
          features: features,
        );
      }
    }

    // No confident match found
    return null;
  }

  /// Classify with temporal smoothing (multiple frames)
  /// This reduces false positives by requiring consistent detection
  static SignRecognitionResult? classifyWithSmoothing(
    List<Pose> recentPoses, {
    int requiredConsecutiveFrames = 3,
  }) {
    if (recentPoses.length < requiredConsecutiveFrames) return null;

    // Classify each recent pose
    final results = <SignRecognitionResult?>[];
    for (var pose in recentPoses.take(requiredConsecutiveFrames)) {
      results.add(classifySign(pose));
    }

    // Check if all results are the same sign
    final firstResult = results.first;
    if (firstResult == null) return null;

    bool allSame = results.every(
      (r) => r != null && r.sign.id == firstResult.sign.id,
    );

    if (allSame) {
      // Calculate average confidence
      final avgConfidence = results
          .map((r) => r!.confidence)
          .reduce((a, b) => a + b) / results.length;

      return SignRecognitionResult(
        sign: firstResult.sign,
        confidence: avgConfidence,
        features: firstResult.features,
      );
    }

    return null;
  }
}

/// Result of sign recognition
class SignRecognitionResult {
  final BimSign sign;
  final double confidence; // 0.0 to 1.0
  final Map<String, double> features;

  SignRecognitionResult({
    required this.sign,
    required this.confidence,
    required this.features,
  });

  bool get isConfident => confidence >= SignClassifier.confidenceThreshold;

  @override
  String toString() {
    return '${sign.word} (${sign.englishTranslation}) - ${(confidence * 100).toStringAsFixed(1)}%';
  }
}
