# SignLink - Complete Implementation Guide

## 🎯 Task 1: Camera Preview Foundation ✅ IN PROGRESS

### Status
- ✅ Dependencies added to pubspec.yaml
- ⚠️ Camera screen needs cleanup (file has duplicates)
- ⏳ Platform permissions pending

### Files Modified
- `pubspec.yaml` - Added camera, permission_handler packages
- `lib/screens/camera_translate.dart` - Working camera implementation ready

### Next Steps for Task 1

#### 1.1 Create Android Manifest Permissions
**File:** `android/app/src/main/AndroidManifest.xml`

Add before `<application>` tag:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />
```

#### 1.2 Create iOS Info.plist Permissions
**File:** `ios/Runner/Info.plist`

Add before `</dict>`:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to detect sign language gestures</string>
```

#### 1.3 Test Camera
```bash
flutter pub get
flutter run
```

**Expected Result:**
- Camera permission dialog appears
- Live camera preview shows
- Debug overlay shows FPS and resolution
- Flip camera button works

---

## 🎯 Task 2A: MediaPipe Hand Tracking Integration

### Approach: Native MediaPipe with Platform Channels

#### 2.1 Android MediaPipe Setup

**Step 1: Add MediaPipe AAR to Android**

Create `android/app/libs/` directory and download MediaPipe Hand AAR from:
https://github.com/google/mediapipe/releases

**Step 2: Update `android/app/build.gradle`**

```gradle
dependencies {
    implementation files('libs/mediapipe-hand-tracking.aar')
    implementation 'com.google.mediapipe:solution-core:latest.release'
}
```

**Step 3: Create Platform Channel Handler**

**File:** `android/app/src/main/kotlin/com/signlink/MainActivity.kt`

```kotlin
package com.signlink

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.mediapipe.framework.Packet
import com.google.mediapipe.framework.PacketGetter
import com.google.mediapipe.formats.proto.LandmarkProto.NormalizedLandmarkList

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.signlink/mediapipe"
    private lateinit var mediaPipeHands: MediaPipeHandsProcessor

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        mediaPipeHands = MediaPipeHandsProcessor(context)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "processFrame" -> {
                        val planes = call.argument<List<Map<String, Any>>>("planes")
                        val width = call.argument<Int>("width") ?: 0
                        val height = call.argument<Int>("height") ?: 0
                        
                        val landmarks = mediaPipeHands.processFrame(planes, width, height)
                        result.success(mapOf("landmarks" to landmarks))
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
```

**Step 4: Create MediaPipe Processor**

**File:** `android/app/src/main/kotlin/com/signlink/MediaPipeHandsProcessor.kt`

```kotlin
package com.signlink

import android.content.Context
import android.graphics.Bitmap
import com.google.mediapipe.solutioncore.CameraInput
import com.google.mediapipe.solutions.hands.Hands
import com.google.mediapipe.solutions.hands.HandsOptions
import com.google.mediapipe.solutions.hands.HandsResult

class MediaPipeHandsProcessor(context: Context) {
    private val hands: Hands
    
    init {
        val options = HandsOptions.builder()
            .setStaticImageMode(false)
            .setMaxNumHands(2)
            .setRunOnGpu(true)
            .setMinDetectionConfidence(0.5f)
            .setMinTrackingConfidence(0.5f)
            .build()
            
        hands = Hands(context, options)
    }
    
    fun processFrame(planes: List<Map<String, Any>>?, width: Int, height: Int): List<List<Double>>? {
        // Convert YUV planes to Bitmap
        val bitmap = convertYUVtoBitmap(planes, width, height)
        
        // Process with MediaPipe
        val result = hands.send(bitmap)
        
        // Extract landmarks
        return result?.multiHandLandmarks()?.firstOrNull()?.landmarkList?.map { landmark ->
            listOf(landmark.x.toDouble(), landmark.y.toDouble(), landmark.z.toDouble())
        }
    }
    
    private fun convertYUVtoBitmap(planes: List<Map<String, Any>>?, width: Int, height: Int): Bitmap {
        // TODO: Implement YUV420 to RGB conversion
        // This is standard Android YUV processing
        return Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
    }
}
```

#### 2.2 Update Dart Side

**File:** `lib/screens/camera_translate.dart`

Uncomment the TODO sections and add:

```dart
import 'package:flutter/services.dart';

class _CameraTranslateScreenState extends State<CameraTranslateScreen>
    with WidgetsBindingObserver {
  static const platform = MethodChannel('com.signlink/mediapipe');
  
  // Uncomment _startFrameProcessing() method
  // The implementation is already in the file
}
```

---

## 🎯 Task 3: Feature Extraction & Classifier

### 3.1 Create Feature Extractor

**File:** `lib/ml/feature_extractor.dart`

```dart
import 'dart:math';

class HandFeatures {
  final List<double> fingerAngles; // 5 fingers
  final List<double> distances; // Key point distances
  final double palmOrientation;
  final double handSize;
  
  HandFeatures({
    required this.fingerAngles,
    required this.distances,
    required this.palmOrientation,
    required this.handSize,
  });
}

class FeatureExtractor {
  /// Extract features from MediaPipe 21-point landmarks
  /// Landmarks: [[x,y,z], [x,y,z], ...] (21 points)
  static HandFeatures extract(List<List<double>> landmarks) {
    if (landmarks.length != 21) {
      throw ArgumentError('Expected 21 landmarks, got ${landmarks.length}');
    }
    
    // MediaPipe hand landmark indices:
    // 0: Wrist
    // 1-4: Thumb, 5-8: Index, 9-12: Middle, 13-16: Ring, 17-20: Pinky
    
    final handSize = _calculateHandSize(landmarks);
    final normalizedLandmarks = _normalizeByHandSize(landmarks, handSize);
    
    final fingerAngles = _calculateFingerAngles(normalizedLandmarks);
    final distances = _calculateKeyDistances(normalizedLandmarks);
    final palmOrientation = _calculatePalmOrientation(normalizedLandmarks);
    
    return HandFeatures(
      fingerAngles: fingerAngles,
      distances: distances,
      palmOrientation: palmOrientation,
      handSize: handSize,
    );
  }
  
  static double _calculateHandSize(List<List<double>> landmarks) {
    final wrist = landmarks[0];
    final middleTip = landmarks[12];
    return _euclideanDistance(wrist, middleTip);
  }
  
  static List<List<double>> _normalizeByHandSize(
    List<List<double>> landmarks,
    double handSize,
  ) {
    return landmarks.map((point) {
      return [point[0] / handSize, point[1] / handSize, point[2] / handSize];
    }).toList();
  }
  
  static List<double> _calculateFingerAngles(List<List<double>> landmarks) {
    // Calculate bend angle for each finger
    final fingers = [
      [1, 2, 3, 4],   // Thumb
      [5, 6, 7, 8],   // Index
      [9, 10, 11, 12], // Middle
      [13, 14, 15, 16], // Ring
      [17, 18, 19, 20], // Pinky
    ];
    
    return fingers.map((indices) {
      return _calculateAngle(
        landmarks[indices[0]],
        landmarks[indices[1]],
        landmarks[indices[2]],
      );
    }).toList();
  }
  
  static List<double> _calculateKeyDistances(List<List<double>> landmarks) {
    // Distance between key points (e.g., thumb tip to index tip)
    return [
      _euclideanDistance(landmarks[4], landmarks[8]),   // Thumb-Index
      _euclideanDistance(landmarks[4], landmarks[12]),  // Thumb-Middle
      _euclideanDistance(landmarks[8], landmarks[12]),  // Index-Middle
      _euclideanDistance(landmarks[12], landmarks[16]), // Middle-Ring
      _euclideanDistance(landmarks[16], landmarks[20]), // Ring-Pinky
    ];
  }
  
  static double _calculatePalmOrientation(List<List<double>> landmarks) {
    final wrist = landmarks[0];
    final middleBase = landmarks[9];
    final dx = middleBase[0] - wrist[0];
    final dy = middleBase[1] - wrist[1];
    return atan2(dy, dx);
  }
  
  static double _euclideanDistance(List<double> p1, List<double> p2) {
    final dx = p1[0] - p2[0];
    final dy = p1[1] - p2[1];
    final dz = p1[2] - p2[2];
    return sqrt(dx * dx + dy * dy + dz * dz);
  }
  
  static double _calculateAngle(
    List<double> p1,
    List<double> p2,
    List<double> p3,
  ) {
    final v1 = [p1[0] - p2[0], p1[1] - p2[1]];
    final v2 = [p3[0] - p2[0], p3[1] - p2[1]];
    
    final dot = v1[0] * v2[0] + v1[1] * v2[1];
    final mag1 = sqrt(v1[0] * v1[0] + v1[1] * v1[1]);
    final mag2 = sqrt(v2[0] * v2[0] + v2[1] * v2[1]);
    
    return acos(dot / (mag1 * mag2));
  }
}
```

### 3.2 Create Decision Tree Classifier

**File:** `lib/ml/sign_classifier.dart`

```dart
import 'feature_extractor.dart';

class SignPrediction {
  final String label;
  final double confidence;
  
  SignPrediction(this.label, this.confidence);
}

class SignClassifier {
  /// Rule-based decision tree for sign classification
  static SignPrediction? predict(HandFeatures features) {
    // Example rules for common signs
    // Expand this with your trained decision tree rules
    
    // "HELLO" - Open hand, fingers extended
    if (_areAllFingersExtended(features.fingerAngles)) {
      return SignPrediction('Hello', 0.9);
    }
    
    // "THANK YOU" - Fingers touching chin area
    if (_isThumbToChest(features.distances)) {
      return SignPrediction('Thank You', 0.85);
    }
    
    // "YES" - Fist with thumb up
    if (_isThumbsUp(features.fingerAngles, features.distances)) {
      return SignPrediction('Yes', 0.88);
    }
    
    // No confident prediction
    return null;
  }
  
  static bool _areAllFingersExtended(List<double> angles) {
    // Angles close to 180 degrees (π radians) mean extended
    return angles.every((angle) => angle > 2.5);
  }
  
  static bool _isThumbToChest(List<double> distances) {
    // Thumb-index distance is small
    return distances[0] < 0.1;
  }
  
  static bool _isThumbsUp(List<double> angles, List<double> distances) {
    // Thumb extended, other fingers curled
    return angles[0] > 2.5 && // Thumb extended
           angles.sublist(1).every((a) => a < 1.5); // Others curled
  }
}
```

---

## 🎯 Task 4: Dataset & Training

### 4.1 Directory Structure

```
/dataset/
  ├── hello/
  │   ├── sample_001.jpg
  │   ├── landmarks_001.json
  │   └── ...
  ├── thank_you/
  └── yes/

/training/
  ├── extract_features.py
  ├── train_classifier.py
  ├── export_model.py
  └── requirements.txt

/models/
  └── decision_tree_rules.json
```

### 4.2 Python Training Script

**File:** `training/train_classifier.py`

```python
import json
import numpy as np
from sklearn.tree import DecisionTreeClassifier, export_text
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report

def load_features(dataset_path):
    """Load extracted features from dataset"""
    X, y = [], []
    # TODO: Implement loading from JSON files
    return np.array(X), np.array(y)

def train_decision_tree(X, y):
    """Train decision tree classifier"""
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42
    )
    
    clf = DecisionTreeClassifier(
        max_depth=10,
        min_samples_split=5,
        random_state=42
    )
    
    clf.fit(X_train, y_train)
    
    # Evaluate
    y_pred = clf.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    print(f'Accuracy: {accuracy:.2f}')
    print(classification_report(y_test, y_pred))
    
    return clf

def export_rules_to_json(clf, feature_names, class_names, output_path):
    """Export decision tree as JSON rules for Dart"""
    tree_rules = export_text(clf, feature_names=feature_names)
    
    rules = {
        'model_version': '1.0',
        'classes': class_names.tolist(),
        'tree_rules': tree_rules,
        # TODO: Convert sklearn tree to JSON structure
    }
    
    with open(output_path, 'w') as f:
        json.dump(rules, f, indent=2)

if __name__ == '__main__':
    X, y = load_features('../dataset/')
    clf = train_decision_tree(X, y)
    export_rules_to_json(
        clf,
        feature_names=['finger_angle_0', 'finger_angle_1', ...],
        class_names=np.array(['Hello', 'ThankYou', 'Yes']),
        output_path='../models/decision_tree_rules.json'
    )
```

---

## 🎯 Task 5: Firebase Integration

### 5.1 Setup Firebase

1. Go to Firebase Console: https://console.firebase.google.com/
2. Create new project: "SignLink"
3. Add Android/iOS apps
4. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
5. Place in respective directories

### 5.2 Create Firebase Service

**File:** `lib/services/firebase_service.dart`

```dart
import 'package:firebase_database/firebase_database.dart';
import '../models/lesson.dart';

class FirebaseService {
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  
  /// Fetch lessons from Firebase
  Future<List<Lesson>> getLessons() async {
    try {
      final snapshot = await _database.child('lessons').get();
      
      if (snapshot.exists) {
        final lessonsMap = snapshot.value as Map<dynamic, dynamic>;
        return lessonsMap.entries.map((entry) {
          final data = entry.value as Map<dynamic, dynamic>;
          return Lesson(
            id: entry.key,
            title: data['title'] ?? '',
            subtitle: data['subtitle'] ?? '',
            durationMinutes: data['duration'] ?? 0,
            unit: data['unit'] ?? 'Unit 1',
            lessonNumber: data['lessonNumber'] ?? 0,
            progress: 0.0,
          );
        }).toList();
      }
      
      // Fallback to mock data
      return MockLessons.getAllLectures();
    } catch (e) {
      print('Error fetching lessons: $e');
      return MockLessons.getAllLectures();
    }
  }
  
  /// Save user progress
  Future<void> saveProgress(String userId, String lessonId, double progress) async {
    await _database
        .child('users/$userId/progress/$lessonId')
        .set({'progress': progress, 'timestamp': DateTime.now().toIso8601String()});
  }
  
  /// Get user progress
  Future<Map<String, double>> getUserProgress(String userId) async {
    final snapshot = await _database.child('users/$userId/progress').get();
    
    if (snapshot.exists) {
      final progressMap = snapshot.value as Map<dynamic, dynamic>;
      return progressMap.map((key, value) {
        return MapEntry(key as String, (value['progress'] as num).toDouble());
      });
    }
    
    return {};
  }
}
```

### 5.3 Firebase Data Structure

**Realtime Database Schema:**

```json
{
  "lessons": {
    "lesson_001": {
      "title": "Finger Spelling A-Z",
      "subtitle": "Master the alphabet",
      "duration": 15,
      "unit": "Unit 1",
      "lessonNumber": 1,
      "videoUrl": "https://...",
      "bim_lexicon": {
        "A": {"image": "url", "description": "..."},
        "B": {"image": "url", "description": "..."}
      }
    }
  },
  "users": {
    "user_id_123": {
      "progress": {
        "lesson_001": {
          "progress": 0.65,
          "timestamp": "2025-11-04T10:30:00Z"
        }
      }
    }
  }
}
```

---

## 🎯 Quick Start Commands

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on Android
flutter run -d android

# 3. Check for errors
flutter analyze

# 4. Run tests (when created)
flutter test

# 5. Build release APK
flutter build apk --release
```

---

## 📋 Acceptance Checklist

### Task 1: Camera Foundation
- [ ] Camera permission dialog appears
- [ ] Live preview shows without crashes
- [ ] FPS counter displays
- [ ] Camera flip works
- [ ] App handles lifecycle (pause/resume)

### Task 2: MediaPipe
- [ ] Platform channel responds
- [ ] 21 landmarks received in Dart
- [ ] Frame rate > 10 FPS
- [ ] Landmarks visible in debug overlay

### Task 3: Classifier
- [ ] Features extracted from landmarks
- [ ] Signs classified with >70% confidence
- [ ] Translation bubble shows predicted label

### Task 4: Training
- [ ] Dataset collected (min 100 samples/sign)
- [ ] Training script runs without errors
- [ ] Exported model/rules in `/models`

### Task 5: Firebase
- [ ] Lessons load from Firebase
- [ ] User progress saved
- [ ] Offline mode works with mock data

---

## 🐛 Common Issues & Solutions

### Issue: Camera permission denied
**Solution:** Clear app data and reinstall, or go to Settings > Apps > SignLink > Permissions

### Issue: MediaPipe AAR not found
**Solution:** Download from official MediaPipe releases and place in `android/app/libs/`

### Issue: Firebase not initializing
**Solution:** Ensure `google-services.json` is in `android/app/` and plugin is added to `build.gradle`

---

## 📚 Resources

- MediaPipe Hands: https://developers.google.com/mediapipe/solutions/vision/hand_landmarker
- Flutter Camera Plugin: https://pub.dev/packages/camera
- Firebase Realtime DB: https://firebase.google.com/docs/database
- BIM Lexicon Dataset: https://www.kaggle.com/datasets (search "sign language")

---

This implementation guide covers Tasks 1-5 comprehensively. Refer to this document as you proceed with implementation. Each task builds on the previous one.
