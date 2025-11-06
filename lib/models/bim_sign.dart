/// BIM Sign Model
/// Represents a Malaysian Sign Language (BIM) sign gesture
class BimSign {
  final String id;
  final String word; // Malay word
  final String englishTranslation;
  final String category; // e.g., "greeting", "number", "basic"
  final String description;
  final String? videoUrl;
  final String? imageUrl;

  BimSign({
    required this.id,
    required this.word,
    required this.englishTranslation,
    required this.category,
    required this.description,
    this.videoUrl,
    this.imageUrl,
  });

  /// Convert from JSON
  factory BimSign.fromJson(Map<String, dynamic> json) {
    return BimSign(
      id: json['id'] as String,
      word: json['word'] as String,
      englishTranslation: json['englishTranslation'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      videoUrl: json['videoUrl'] as String?,
      imageUrl: json['imageUrl'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'word': word,
      'englishTranslation': englishTranslation,
      'category': category,
      'description': description,
      'videoUrl': videoUrl,
      'imageUrl': imageUrl,
    };
  }
}

/// Mock BIM Signs for initial testing
/// Based on common daily communication phrases
class MockBimSigns {
  static final List<BimSign> basicSigns = [
    BimSign(
      id: 'bim_001',
      word: 'Terima Kasih',
      englishTranslation: 'Thank You',
      category: 'greeting',
      description: 'Right hand touches chin, then moves forward',
    ),
    BimSign(
      id: 'bim_002',
      word: 'Salam',
      englishTranslation: 'Hello/Peace',
      category: 'greeting',
      description: 'Right hand raised, palm facing forward at shoulder height',
    ),
    BimSign(
      id: 'bim_003',
      word: 'Ya',
      englishTranslation: 'Yes',
      category: 'basic',
      description: 'Fist nodding motion (like nodding head)',
    ),
    BimSign(
      id: 'bim_004',
      word: 'Tidak',
      englishTranslation: 'No',
      category: 'basic',
      description: 'Hand waving side to side at chest level',
    ),
    BimSign(
      id: 'bim_005',
      word: 'Tolong',
      englishTranslation: 'Help/Please',
      category: 'basic',
      description: 'Both hands together, moving upward at chest',
    ),
    BimSign(
      id: 'bim_006',
      word: 'Maaf',
      englishTranslation: 'Sorry',
      category: 'basic',
      description: 'Right hand circles over heart/chest area',
    ),
    BimSign(
      id: 'bim_007',
      word: 'Nama',
      englishTranslation: 'Name',
      category: 'basic',
      description: 'Index fingers tap together in front of body',
    ),
    BimSign(
      id: 'bim_008',
      word: 'Saya',
      englishTranslation: 'I/Me',
      category: 'basic',
      description: 'Point index finger to self/chest',
    ),
    BimSign(
      id: 'bim_009',
      word: 'Awak',
      englishTranslation: 'You',
      category: 'basic',
      description: 'Point index finger forward toward person',
    ),
    BimSign(
      id: 'bim_010',
      word: 'Faham',
      englishTranslation: 'Understand',
      category: 'basic',
      description: 'Finger taps side of forehead/temple',
    ),
  ];

  static BimSign? getSignById(String id) {
    try {
      return basicSigns.firstWhere((sign) => sign.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<BimSign> getSignsByCategory(String category) {
    return basicSigns.where((sign) => sign.category == category).toList();
  }
}
