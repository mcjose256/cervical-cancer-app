import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';
import '../utils/date_helper.dart';
import '../utils/validators.dart';

/// Model for managing histopathology images in the cervical cancer diagnosis platform
/// Handles image metadata, quality assessment, and AI analysis integration
class ImageModel {
  // ==========================================================================
  // CORE PROPERTIES
  // ==========================================================================
  
  final String? id; // Firestore document ID
  final String specimenId; // Link to specimen
  final String patientId; // Link to patient for quick queries
  
  // File Information
  final String fileName; // Unique generated filename
  final String originalFileName; // User's original filename
  final int fileSize; // File size in bytes
  final String fileType; // MIME type (image/jpeg, image/png)
  final Map<String, int> resolution; // {'width': 1920, 'height': 1080}
  
  // Medical Context
  final String? magnification; // Microscope magnification (e.g., "40x", "100x")
  final String? staining; // Staining type (H&E, PAS, etc.)
  
  // Storage
  final String storageUrl; // Firebase Storage download URL
  final String? thumbnailUrl; // Compressed thumbnail URL
  
  // Metadata
  final String uploadedBy; // User ID who uploaded
  final String captureDevice; // Camera/scanner used
  final DateTime captureDate; // When image was captured
  final int qualityScore; // 1-10 quality assessment
  
  // Processing Status
  final bool isProcessed; // Image preprocessing complete
  final bool isAnalyzed; // AI analysis complete
  
  // System Fields
  final DateTime createdAt; // Upload timestamp
  final DateTime? updatedAt; // Last modification
  final Map<String, dynamic>? metadata; // Additional flexible data

  ImageModel({
    this.id,
    required this.specimenId,
    required this.patientId,
    required this.fileName,
    required this.originalFileName,
    required this.fileSize,
    required this.fileType,
    required this.resolution,
    this.magnification,
    this.staining,
    required this.storageUrl,
    this.thumbnailUrl,
    required this.uploadedBy,
    required this.captureDevice,
    required this.captureDate,
    required this.qualityScore,
    this.isProcessed = false,
    this.isAnalyzed = false,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  // ==========================================================================
  // COMPUTED PROPERTIES
  // ==========================================================================

  /// Get file extension from filename
  String get fileExtension {
    final parts = fileName.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : '';
  }

  /// Human-readable file size
  String get fileSizeFormatted {
    if (fileSize < 1024) return '${fileSize}B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)}KB';
    if (fileSize < 1024 * 1024 * 1024) return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)}MB';
    return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)}GB';
  }

  /// Image dimensions as string
  String get dimensions => '${resolution['width']}x${resolution['height']}';

  /// Aspect ratio
  double get aspectRatio {
    final width = resolution['width'] ?? 1;
    final height = resolution['height'] ?? 1;
    return width / height;
  }

  /// Quality category based on score
  String get qualityCategory {
    if (qualityScore >= 9) return 'excellent';
    if (qualityScore >= 7) return 'good';
    if (qualityScore >= 5) return 'acceptable';
    if (qualityScore >= 3) return 'poor';
    return 'unacceptable';
  }

  /// Check if high resolution (suitable for detailed analysis)
  bool get isHighResolution {
    final width = resolution['width'] ?? 0;
    final height = resolution['height'] ?? 0;
    return width >= 1920 && height >= 1080;
  }

  /// Check if suitable for AI analysis
  bool get isSuitableForAI {
    return qualityScore >= 5 && 
           isHighResolution && 
           _isValidImageFormat(fileType) &&
           fileSize <= AppConstants.maxImageSizeForAI;
  }

  /// Processing status as string
  String get processingStatus {
    if (isAnalyzed) return 'analyzed';
    if (isProcessed) return 'processed';
    return 'uploaded';
  }

  /// Check if image is recent (captured within last 24 hours)
  bool get isRecent => DateTime.now().difference(captureDate).inHours < 24;

  /// Display name for capture device
  String get captureDeviceDisplayName {
    switch (captureDevice.toLowerCase()) {
      case 'mobile_camera':
        return 'Mobile Camera';
      case 'digital_microscope':
        return 'Digital Microscope';
      case 'whole_slide_scanner':
        return 'Whole Slide Scanner';
      case 'dslr_camera':
        return 'DSLR Camera';
      default:
        return captureDevice;
    }
  }

  /// Display name for staining type
  String get stainingDisplayName {
    if (staining == null) return 'Not specified';
    
    switch (staining!.toLowerCase()) {
      case 'he':
      case 'h&e':
        return 'Hematoxylin & Eosin (H&E)';
      case 'pas':
        return 'Periodic Acid-Schiff (PAS)';
      case 'trichrome':
        return 'Trichrome Stain';
      case 'immunohistochemistry':
        return 'Immunohistochemistry';
      default:
        return staining!;
    }
  }

  // ==========================================================================
  // VALIDATION METHODS
  // ==========================================================================

  /// Validate image data
  Map<String, String> validate() {
    final errors = <String, String>{};

    if (specimenId.isEmpty) {
      errors['specimenId'] = 'Specimen ID is required';
    }

    if (patientId.isEmpty) {
      errors['patientId'] = 'Patient ID is required';
    }

    if (fileName.isEmpty) {
      errors['fileName'] = 'File name is required';
    }

    if (originalFileName.isEmpty) {
      errors['originalFileName'] = 'Original file name is required';
    }

    if (fileSize <= 0) {
      errors['fileSize'] = 'Invalid file size';
    }

    if (fileSize > AppConstants.maxImageSize) {
      errors['fileSize'] = 'File size exceeds maximum limit (${AppConstants.maxImageSize ~/ (1024 * 1024)}MB)';
    }

    if (!_isValidImageFormat(fileType)) {
      errors['fileType'] = 'Unsupported file format. Supported: ${AppConstants.supportedImageFormats.join(', ')}';
    }

    if (resolution.isEmpty || 
        (resolution['width'] ?? 0) <= 0 || 
        (resolution['height'] ?? 0) <= 0) {
      errors['resolution'] = 'Valid image resolution is required';
    }

    if (storageUrl.isEmpty) {
      errors['storageUrl'] = 'Storage URL is required';
    }

    if (uploadedBy.isEmpty) {
      errors['uploadedBy'] = 'Uploaded by user ID is required';
    }

    if (captureDevice.isEmpty) {
      errors['captureDevice'] = 'Capture device is required';
    }

    if (qualityScore < 1 || qualityScore > 10) {
      errors['qualityScore'] = 'Quality score must be between 1 and 10';
    }

    if (captureDate.isAfter(DateTime.now())) {
      errors['captureDate'] = 'Capture date cannot be in the future';
    }

    return errors;
  }

  /// Validate specifically for AI analysis
  Map<String, String> validateForAI() {
    final errors = <String, String>{};

    if (qualityScore < 5) {
      errors['quality'] = 'Image quality too low for AI analysis (minimum score: 5)';
    }

    if (!_isValidImageFormat(fileType)) {
      errors['format'] = 'Image format not supported for AI analysis';
    }

    if (fileSize > AppConstants.maxImageSizeForAI) {
      errors['size'] = 'Image file too large for AI processing';
    }

    final width = resolution['width'] ?? 0;
    final height = resolution['height'] ?? 0;
    
    if (width < 224 || height < 224) {
      errors['resolution'] = 'Resolution too low for AI analysis (minimum 224x224)';
    }

    return errors;
  }

  /// Check if ready for AI analysis
  bool get isReadyForAI => validateForAI().isEmpty;

  // ==========================================================================
  // FIRESTORE SERIALIZATION
  // ==========================================================================

  /// Convert ImageModel object to Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'specimenId': specimenId,
      'patientId': patientId,
      'fileName': fileName,
      'originalFileName': originalFileName,
      'fileSize': fileSize,
      'fileType': fileType,
      'resolution': resolution,
      'magnification': magnification,
      'staining': staining,
      'storageUrl': storageUrl,
      'thumbnailUrl': thumbnailUrl,
      'uploadedBy': uploadedBy,
      'captureDevice': captureDevice,
      'captureDate': Timestamp.fromDate(captureDate),
      'qualityScore': qualityScore,
      'isProcessed': isProcessed,
      'isAnalyzed': isAnalyzed,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'metadata': metadata,
      
      // Computed fields for queries
      'fileExtension': fileExtension,
      'fileSizeFormatted': fileSizeFormatted,
      'dimensions': dimensions,
      'aspectRatio': aspectRatio,
      'qualityCategory': qualityCategory,
      'isHighResolution': isHighResolution,
      'isSuitableForAI': isSuitableForAI,
      'isRecent': isRecent,
      'captureDeviceDisplay': captureDeviceDisplayName,
      'stainingDisplay': stainingDisplayName,
      'searchTerms': _generateSearchTerms(),
    };
  }

  /// Create ImageModel object from Firestore document
  factory ImageModel.fromMap(Map<String, dynamic> map, String documentId) {
    return ImageModel(
      id: documentId,
      specimenId: map['specimenId']?.toString() ?? '',
      patientId: map['patientId']?.toString() ?? '',
      fileName: map['fileName']?.toString() ?? '',
      originalFileName: map['originalFileName']?.toString() ?? '',
      fileSize: map['fileSize']?.toInt() ?? 0,
      fileType: map['fileType']?.toString() ?? '',
      resolution: Map<String, int>.from(map['resolution'] ?? {}),
      magnification: map['magnification']?.toString(),
      staining: map['staining']?.toString(),
      storageUrl: map['storageUrl']?.toString() ?? '',
      thumbnailUrl: map['thumbnailUrl']?.toString(),
      uploadedBy: map['uploadedBy']?.toString() ?? '',
      captureDevice: map['captureDevice']?.toString() ?? '',
      captureDate: _parseTimestamp(map['captureDate']),
      qualityScore: map['qualityScore']?.toInt() ?? 5,
      isProcessed: map['isProcessed'] ?? false,
      isAnalyzed: map['isAnalyzed'] ?? false,
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseTimestamp(map['updatedAt']) : null,
      metadata: map['metadata'] != null ? Map<String, dynamic>.from(map['metadata']) : null,
    );
  }

  /// Create ImageModel from Firestore DocumentSnapshot
  factory ImageModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ImageModel.fromMap(data, snapshot.id);
  }

  /// Safely parse Timestamp from dynamic value
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is String) return DateTime.tryParse(timestamp) ?? DateTime.now();
    return DateTime.now();
  }

  // ==========================================================================
  // PRIVATE HELPER METHODS
  // ==========================================================================

  /// Check if image format is supported
  bool _isValidImageFormat(String mimeType) {
    // Convert MIME type to extension for checking
    String extension = '';
    switch (mimeType.toLowerCase()) {
      case 'image/jpeg':
        extension = 'jpg';
        break;
      case 'image/jpg':
        extension = 'jpg';
        break;
      case 'image/png':
        extension = 'png';
        break;
      case 'image/tiff':
        extension = 'tiff';
        break;
      case 'image/bmp':
        extension = 'bmp';
        break;
      case 'image/webp':
        extension = 'webp';
        break;
      default:
        // Try to extract from MIME type
        if (mimeType.startsWith('image/')) {
          extension = mimeType.substring(6);
        }
    }
    
    return AppConstants.supportedImageFormats.contains(extension);
  }

  /// Generate search terms for efficient Firestore queries
  List<String> _generateSearchTerms() {
    final terms = <String>[];
    
    // Identifiers
    terms.add(specimenId.toLowerCase());
    terms.add(patientId.toLowerCase());
    terms.add(fileName.toLowerCase());
    terms.add(originalFileName.toLowerCase());
    
    // Technical details
    terms.add(fileType.toLowerCase());
    terms.add(captureDevice.toLowerCase());
    if (magnification != null) terms.add(magnification!.toLowerCase());
    if (staining != null) terms.add(staining!.toLowerCase());
    
    // Personnel
    terms.add(uploadedBy.toLowerCase());
    
    // Status
    terms.add(qualityCategory.toLowerCase());
    terms.add(processingStatus.toLowerCase());
    
    // Date-based terms
    terms.add(DateHelper.formatDate(captureDate));
    terms.add(DateHelper.formatDate(createdAt));
    
    // Remove duplicates and empty strings
    return terms.where((term) => term.isNotEmpty).toSet().toList();
  }

  // ==========================================================================
  // COPY AND UPDATE METHODS
  // ==========================================================================

  /// Create a copy of ImageModel with updated fields
  ImageModel copyWith({
    String? id,
    String? specimenId,
    String? patientId,
    String? fileName,
    String? originalFileName,
    int? fileSize,
    String? fileType,
    Map<String, int>? resolution,
    String? magnification,
    String? staining,
    String? storageUrl,
    String? thumbnailUrl,
    String? uploadedBy,
    String? captureDevice,
    DateTime? captureDate,
    int? qualityScore,
    bool? isProcessed,
    bool? isAnalyzed,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return ImageModel(
      id: id ?? this.id,
      specimenId: specimenId ?? this.specimenId,
      patientId: patientId ?? this.patientId,
      fileName: fileName ?? this.fileName,
      originalFileName: originalFileName ?? this.originalFileName,
      fileSize: fileSize ?? this.fileSize,
      fileType: fileType ?? this.fileType,
      resolution: resolution ?? this.resolution,
      magnification: magnification ?? this.magnification,
      staining: staining ?? this.staining,
      storageUrl: storageUrl ?? this.storageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      captureDevice: captureDevice ?? this.captureDevice,
      captureDate: captureDate ?? this.captureDate,
      qualityScore: qualityScore ?? this.qualityScore,
      isProcessed: isProcessed ?? this.isProcessed,
      isAnalyzed: isAnalyzed ?? this.isAnalyzed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  // ==========================================================================
  // FACTORY CONSTRUCTORS
  // ==========================================================================

  /// Create a sample ImageModel for testing
  factory ImageModel.sample({
    String? id,
    String specimenId = 'specimen_001',
    String patientId = 'patient_001',
    int qualityScore = 8,
    String processingStatus = 'uploaded',
  }) {
    final now = DateTime.now();
    
    return ImageModel(
      id: id,
      specimenId: specimenId,
      patientId: patientId,
      fileName: 'cervical_${DateTime.now().millisecondsSinceEpoch}.jpg',
      originalFileName: 'sample_image.jpg',
      fileSize: 2048000, // 2MB
      fileType: 'image/jpeg',
      resolution: {'width': 1920, 'height': 1080},
      magnification: '40x',
      staining: 'he',
      storageUrl: 'https://storage.googleapis.com/sample/image.jpg',
      uploadedBy: 'user_001',
      captureDevice: 'digital_microscope',
      captureDate: now.subtract(Duration(minutes: 30)),
      qualityScore: qualityScore,
      isProcessed: processingStatus != 'uploaded',
      isAnalyzed: processingStatus == 'analyzed',
      createdAt: now,
    );
  }

  /// Create an empty ImageModel template for forms
  factory ImageModel.empty({
    required String specimenId,
    required String patientId,
  }) {
    final now = DateTime.now();
    
    return ImageModel(
      specimenId: specimenId,
      patientId: patientId,
      fileName: '',
      originalFileName: '',
      fileSize: 0,
      fileType: '',
      resolution: {},
      storageUrl: '',
      uploadedBy: '',
      captureDevice: '',
      captureDate: now,
      qualityScore: 5,
      createdAt: now,
    );
  }

  // ==========================================================================
  // UTILITY METHODS
  // ==========================================================================

  /// Generate Firebase Storage path for this image
  String generateStoragePath() {
    return 'images/$patientId/$specimenId/$fileName';
  }

  /// Generate thumbnail path
  String generateThumbnailPath() {
    final nameWithoutExt = fileName.replaceAll(RegExp(r'\.[^.]*$'), '');
    return 'thumbnails/$patientId/$specimenId/${nameWithoutExt}_thumb.jpg';
  }

  /// Check if image needs reprocessing
  bool needsReprocessing() {
    return !isProcessed || 
           (updatedAt != null && updatedAt!.isAfter(createdAt.add(Duration(days: 1))));
  }

  /// Get color for quality indicator
  String getQualityColor() {
    switch (qualityCategory) {
      case 'excellent':
        return '#4CAF50'; // Green
      case 'good':
        return '#8BC34A'; // Light Green
      case 'acceptable':
        return '#FFC107'; // Amber
      case 'poor':
        return '#FF9800'; // Orange
      case 'unacceptable':
        return '#F44336'; // Red
      default:
        return '#9E9E9E'; // Grey
    }
  }

  @override
  String toString() {
    return 'ImageModel(id: $id, fileName: $fileName, qualityScore: $qualityScore, isAnalyzed: $isAnalyzed)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ImageModel && 
           other.id == id &&
           other.fileName == fileName &&
           other.specimenId == specimenId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ fileName.hashCode ^ specimenId.hashCode;
  }
}