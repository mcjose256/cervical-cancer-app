import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';
import '../utils/date_helper.dart';

/// Model for AI analysis results and human-in-the-loop validation
/// Handles Landing AI predictions and pathologist reviews for cervical cancer diagnosis
class AIAnalysis {
  // ==========================================================================
  // CORE PROPERTIES
  // ==========================================================================
  
  final String? id; // Firestore document ID
  final String imageId; // Reference to analyzed image
  final String specimenId; // Reference to specimen
  final String patientId; // Reference to patient for quick queries
  
  // AI Analysis Results
  final String aiModelVersion; // Landing AI model version used
  final String prediction; // AI classification result
  final double confidence; // Confidence score (0.0 - 1.0)
  final Map<String, double> classificationScores; // All class probabilities
  final Map<String, dynamic> rawResults; // Complete AI response
  
  // Analysis Metadata  
  final DateTime analyzedAt; // When AI analysis was performed
  final String analysisId; // Unique analysis session ID
  final int processingTimeMs; // Processing time in milliseconds
  final String? errorMessage; // Any AI processing errors
  
  // Human Review (Human-in-the-Loop)
  final String reviewStatus; // pending, reviewed, approved, rejected
  final String? reviewedBy; // Pathologist who reviewed
  final DateTime? reviewedAt; // Review timestamp
  final String? pathologistDiagnosis; // Expert diagnosis
  final String? reviewNotes; // Pathologist's notes
  final bool? agreesWithAI; // Whether pathologist agrees with AI
  
  // Final Diagnosis
  final String finalDiagnosis; // Agreed final diagnosis
  final String diagnosticConfidence; // high, medium, low
  final bool requiresSecondOpinion; // Flag for complex cases
  final String? secondOpinionBy; // Second pathologist if needed
  final DateTime? secondOpinionAt; // Second review timestamp
  
  // Quality Metrics
  final int imageQualityScore; // Image quality at time of analysis
  final bool isHighConfidence; // AI confidence above threshold
  final List<String> qualityFlags; // Any quality concerns
  final Map<String, dynamic>? additionalMetrics; // Extra analysis data
  
  // System Fields
  final DateTime createdAt; // Record creation
  final DateTime? updatedAt; // Last modification
  final bool isActive; // For soft delete
  final String? notes; // Additional notes

  AIAnalysis({
    this.id,
    required this.imageId,
    required this.specimenId,
    required this.patientId,
    required this.aiModelVersion,
    required this.prediction,
    required this.confidence,
    required this.classificationScores,
    required this.rawResults,
    required this.analyzedAt,
    required this.analysisId,
    required this.processingTimeMs,
    this.errorMessage,
    this.reviewStatus = 'pending',
    this.reviewedBy,
    this.reviewedAt,
    this.pathologistDiagnosis,
    this.reviewNotes,
    this.agreesWithAI,
    required this.finalDiagnosis,
    this.diagnosticConfidence = 'medium',
    this.requiresSecondOpinion = false,
    this.secondOpinionBy,
    this.secondOpinionAt,
    required this.imageQualityScore,
    required this.isHighConfidence,
    this.qualityFlags = const [],
    this.additionalMetrics,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
    this.notes,
  });

  // ==========================================================================
  // COMPUTED PROPERTIES
  // ==========================================================================

  /// Get confidence level as string
  String get confidenceLevel {
    if (confidence >= AppConstants.highConfidenceThreshold) return 'high';
    if (confidence >= AppConstants.aiConfidenceThreshold) return 'medium';
    return 'low';
  }

  /// Get confidence as percentage
  String get confidencePercentage => '${(confidence * 100).toStringAsFixed(1)}%';

  /// Check if analysis needs human review
  bool get needsReview {
    return reviewStatus == 'pending' || 
           confidence < AppConstants.aiConfidenceThreshold ||
           qualityFlags.isNotEmpty;
  }

  /// Check if review is complete
  bool get isReviewComplete {
    return reviewStatus == 'approved' || reviewStatus == 'rejected';
  }

  /// Get review status display name
  String get reviewStatusDisplayName {
    switch (reviewStatus) {
      case 'pending':
        return 'Awaiting Review';
      case 'reviewed':
        return 'Under Review';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Unknown Status';
    }
  }

  /// Get diagnosis display name
  String get diagnosisDisplayName {
    switch (finalDiagnosis.toLowerCase()) {
      case 'normal':
        return 'Normal/Negative';
      case 'cin1':
        return 'CIN I (Low-grade lesion)';
      case 'cin2':
        return 'CIN II (High-grade lesion)';
      case 'cin3':
        return 'CIN III (High-grade lesion)';
      case 'invasive_carcinoma':
        return 'Invasive Carcinoma';
      case 'inconclusive':
        return 'Inconclusive';
      default:
        return finalDiagnosis;
    }
  }

  /// Get risk level based on diagnosis
  String get riskLevel {
    switch (finalDiagnosis.toLowerCase()) {
      case 'normal':
        return 'low';
      case 'cin1':
        return 'low';
      case 'cin2':
        return 'moderate';
      case 'cin3':
        return 'high';
      case 'invasive_carcinoma':
        return 'critical';
      case 'inconclusive':
        return 'unknown';
      default:
        return 'unknown';
    }
  }

  /// Get processing time in human readable format
  String get processingTimeFormatted {
    if (processingTimeMs < 1000) return '${processingTimeMs}ms';
    if (processingTimeMs < 60000) return '${(processingTimeMs / 1000).toStringAsFixed(1)}s';
    return '${(processingTimeMs / 60000).toStringAsFixed(1)}min';
  }

  /// Check if analysis was recent (within last hour)
  bool get isRecent => DateTime.now().difference(analyzedAt).inHours < 1;

  /// Get agreement status with pathologist
  String get agreementStatus {
    if (agreesWithAI == null) return 'not_reviewed';
    return agreesWithAI! ? 'agrees' : 'disagrees';
  }

  /// Check if case is urgent (high risk or disagreement)
  bool get isUrgent {
    return riskLevel == 'critical' || 
           riskLevel == 'high' || 
           agreesWithAI == false ||
           requiresSecondOpinion;
  }

  // ==========================================================================
  // CLASSIFICATION HELPERS
  // ==========================================================================

  /// Get top N classification results
  List<MapEntry<String, double>> getTopClassifications(int n) {
    final sorted = classificationScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(n).toList();
  }

  /// Get classification score for specific class
  double getClassificationScore(String className) {
    return classificationScores[className] ?? 0.0;
  }

  /// Check if AI is confident about prediction
  bool get isAIConfident => confidence >= AppConstants.aiConfidenceThreshold;

  /// Get confidence color indicator
  String getConfidenceColor() {
    if (confidence >= AppConstants.highConfidenceThreshold) return '#4CAF50'; // Green
    if (confidence >= AppConstants.aiConfidenceThreshold) return '#FFC107'; // Amber
    return '#F44336'; // Red
  }

  // ==========================================================================
  // VALIDATION METHODS
  // ==========================================================================

  /// Validate analysis data
  Map<String, String> validate() {
    final errors = <String, String>{};

    if (imageId.isEmpty) {
      errors['imageId'] = 'Image ID is required';
    }

    if (specimenId.isEmpty) {
      errors['specimenId'] = 'Specimen ID is required';
    }

    if (patientId.isEmpty) {
      errors['patientId'] = 'Patient ID is required';
    }

    if (aiModelVersion.isEmpty) {
      errors['aiModelVersion'] = 'AI model version is required';
    }

    if (prediction.isEmpty) {
      errors['prediction'] = 'AI prediction is required';
    }

    if (confidence < 0.0 || confidence > 1.0) {
      errors['confidence'] = 'Confidence must be between 0.0 and 1.0';
    }

    if (classificationScores.isEmpty) {
      errors['classificationScores'] = 'Classification scores are required';
    }

    if (analysisId.isEmpty) {
      errors['analysisId'] = 'Analysis ID is required';
    }

    if (processingTimeMs < 0) {
      errors['processingTimeMs'] = 'Processing time cannot be negative';
    }

    if (imageQualityScore < 1 || imageQualityScore > 10) {
      errors['imageQualityScore'] = 'Image quality score must be between 1 and 10';
    }

    if (finalDiagnosis.isEmpty) {
      errors['finalDiagnosis'] = 'Final diagnosis is required';
    }

    // Validate review data if review is complete
    if (isReviewComplete) {
      if (reviewedBy == null || reviewedBy!.isEmpty) {
        errors['reviewedBy'] = 'Reviewer ID required for completed reviews';
      }
      if (reviewedAt == null) {
        errors['reviewedAt'] = 'Review timestamp required for completed reviews';
      }
    }

    return errors;
  }

  /// Check if analysis is valid
  bool get isValid => validate().isEmpty;

  // ==========================================================================
  // FIRESTORE SERIALIZATION
  // ==========================================================================

  /// Convert AIAnalysis to Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'imageId': imageId,
      'specimenId': specimenId,
      'patientId': patientId,
      'aiModelVersion': aiModelVersion,
      'prediction': prediction,
      'confidence': confidence,
      'classificationScores': classificationScores,
      'rawResults': rawResults,
      'analyzedAt': Timestamp.fromDate(analyzedAt),
      'analysisId': analysisId,
      'processingTimeMs': processingTimeMs,
      'errorMessage': errorMessage,
      'reviewStatus': reviewStatus,
      'reviewedBy': reviewedBy,
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'pathologistDiagnosis': pathologistDiagnosis,
      'reviewNotes': reviewNotes,
      'agreesWithAI': agreesWithAI,
      'finalDiagnosis': finalDiagnosis,
      'diagnosticConfidence': diagnosticConfidence,
      'requiresSecondOpinion': requiresSecondOpinion,
      'secondOpinionBy': secondOpinionBy,
      'secondOpinionAt': secondOpinionAt != null ? Timestamp.fromDate(secondOpinionAt!) : null,
      'imageQualityScore': imageQualityScore,
      'isHighConfidence': isHighConfidence,
      'qualityFlags': qualityFlags,
      'additionalMetrics': additionalMetrics,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isActive': isActive,
      'notes': notes,
      
      // Computed fields for queries
      'confidenceLevel': confidenceLevel,
      'confidencePercentage': confidencePercentage,
      'needsReview': needsReview,
      'isReviewComplete': isReviewComplete,
      'diagnosisDisplayName': diagnosisDisplayName,
      'riskLevel': riskLevel,
      'processingTimeFormatted': processingTimeFormatted,
      'isRecent': isRecent,
      'agreementStatus': agreementStatus,
      'isUrgent': isUrgent,
      'isAIConfident': isAIConfident,
      'searchTerms': _generateSearchTerms(),
    };
  }

  /// Create AIAnalysis from Firestore document
  factory AIAnalysis.fromMap(Map<String, dynamic> map, String documentId) {
    return AIAnalysis(
      id: documentId,
      imageId: map['imageId']?.toString() ?? '',
      specimenId: map['specimenId']?.toString() ?? '',
      patientId: map['patientId']?.toString() ?? '',
      aiModelVersion: map['aiModelVersion']?.toString() ?? '',
      prediction: map['prediction']?.toString() ?? '',
      confidence: (map['confidence'] as num?)?.toDouble() ?? 0.0,
      classificationScores: Map<String, double>.from(map['classificationScores'] ?? {}),
      rawResults: Map<String, dynamic>.from(map['rawResults'] ?? {}),
      analyzedAt: _parseTimestamp(map['analyzedAt']),
      analysisId: map['analysisId']?.toString() ?? '',
      processingTimeMs: map['processingTimeMs']?.toInt() ?? 0,
      errorMessage: map['errorMessage']?.toString(),
      reviewStatus: map['reviewStatus']?.toString() ?? 'pending',
      reviewedBy: map['reviewedBy']?.toString(),
      reviewedAt: map['reviewedAt'] != null ? _parseTimestamp(map['reviewedAt']) : null,
      pathologistDiagnosis: map['pathologistDiagnosis']?.toString(),
      reviewNotes: map['reviewNotes']?.toString(),
      agreesWithAI: map['agreesWithAI'] as bool?,
      finalDiagnosis: map['finalDiagnosis']?.toString() ?? '',
      diagnosticConfidence: map['diagnosticConfidence']?.toString() ?? 'medium',
      requiresSecondOpinion: map['requiresSecondOpinion'] ?? false,
      secondOpinionBy: map['secondOpinionBy']?.toString(),
      secondOpinionAt: map['secondOpinionAt'] != null ? _parseTimestamp(map['secondOpinionAt']) : null,
      imageQualityScore: map['imageQualityScore']?.toInt() ?? 5,
      isHighConfidence: map['isHighConfidence'] ?? false,
      qualityFlags: List<String>.from(map['qualityFlags'] ?? []),
      additionalMetrics: map['additionalMetrics'] != null 
        ? Map<String, dynamic>.from(map['additionalMetrics']) 
        : null,
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseTimestamp(map['updatedAt']) : null,
      isActive: map['isActive'] ?? true,
      notes: map['notes']?.toString(),
    );
  }

  /// Create AIAnalysis from Firestore DocumentSnapshot
  factory AIAnalysis.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return AIAnalysis.fromMap(data, snapshot.id);
  }

  /// Safely parse Timestamp from dynamic value
  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is String) return DateTime.tryParse(timestamp) ?? DateTime.now();
    return DateTime.now();
  }

  /// Generate search terms for efficient Firestore queries
  List<String> _generateSearchTerms() {
    final terms = <String>[];
    
    // Identifiers
    terms.add(imageId.toLowerCase());
    terms.add(specimenId.toLowerCase());
    terms.add(patientId.toLowerCase());
    terms.add(analysisId.toLowerCase());
    
    // AI Results
    terms.add(prediction.toLowerCase());
    terms.add(aiModelVersion.toLowerCase());
    terms.add(confidenceLevel.toLowerCase());
    
    // Diagnosis
    terms.add(finalDiagnosis.toLowerCase());
    terms.add(riskLevel.toLowerCase());
    terms.add(diagnosticConfidence.toLowerCase());
    
    // Review Status
    terms.add(reviewStatus.toLowerCase());
    terms.add(agreementStatus.toLowerCase());
    if (reviewedBy != null) terms.add(reviewedBy!.toLowerCase());
    if (pathologistDiagnosis != null) terms.add(pathologistDiagnosis!.toLowerCase());
    
    // Flags and Status
    terms.addAll(qualityFlags.map((flag) => flag.toLowerCase()));
    if (isUrgent) terms.add('urgent');
    if (needsReview) terms.add('needs_review');
    if (requiresSecondOpinion) terms.add('second_opinion');
    
    // Date-based terms
    terms.add(DateHelper.formatDate(analyzedAt));
    terms.add(DateHelper.formatDate(createdAt));
    
    // Remove duplicates and empty strings
    return terms.where((term) => term.isNotEmpty).toSet().toList();
  }

  // ==========================================================================
  // COPY AND UPDATE METHODS
  // ==========================================================================

  /// Create a copy of AIAnalysis with updated fields
  AIAnalysis copyWith({
    String? id,
    String? imageId,
    String? specimenId,
    String? patientId,
    String? aiModelVersion,
    String? prediction,
    double? confidence,
    Map<String, double>? classificationScores,
    Map<String, dynamic>? rawResults,
    DateTime? analyzedAt,
    String? analysisId,
    int? processingTimeMs,
    String? errorMessage,
    String? reviewStatus,
    String? reviewedBy,
    DateTime? reviewedAt,
    String? pathologistDiagnosis,
    String? reviewNotes,
    bool? agreesWithAI,
    String? finalDiagnosis,
    String? diagnosticConfidence,
    bool? requiresSecondOpinion,
    String? secondOpinionBy,
    DateTime? secondOpinionAt,
    int? imageQualityScore,
    bool? isHighConfidence,
    List<String>? qualityFlags,
    Map<String, dynamic>? additionalMetrics,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    String? notes,
  }) {
    return AIAnalysis(
      id: id ?? this.id,
      imageId: imageId ?? this.imageId,
      specimenId: specimenId ?? this.specimenId,
      patientId: patientId ?? this.patientId,
      aiModelVersion: aiModelVersion ?? this.aiModelVersion,
      prediction: prediction ?? this.prediction,
      confidence: confidence ?? this.confidence,
      classificationScores: classificationScores ?? this.classificationScores,
      rawResults: rawResults ?? this.rawResults,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      analysisId: analysisId ?? this.analysisId,
      processingTimeMs: processingTimeMs ?? this.processingTimeMs,
      errorMessage: errorMessage ?? this.errorMessage,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      pathologistDiagnosis: pathologistDiagnosis ?? this.pathologistDiagnosis,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      agreesWithAI: agreesWithAI ?? this.agreesWithAI,
      finalDiagnosis: finalDiagnosis ?? this.finalDiagnosis,
      diagnosticConfidence: diagnosticConfidence ?? this.diagnosticConfidence,
      requiresSecondOpinion: requiresSecondOpinion ?? this.requiresSecondOpinion,
      secondOpinionBy: secondOpinionBy ?? this.secondOpinionBy,
      secondOpinionAt: secondOpinionAt ?? this.secondOpinionAt,
      imageQualityScore: imageQualityScore ?? this.imageQualityScore,
      isHighConfidence: isHighConfidence ?? this.isHighConfidence,
      qualityFlags: qualityFlags ?? this.qualityFlags,
      additionalMetrics: additionalMetrics ?? this.additionalMetrics,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
    );
  }

  // ==========================================================================
  // FACTORY CONSTRUCTORS
  // ==========================================================================

  /// Create a sample AIAnalysis for testing
  factory AIAnalysis.sample({
    String? id,
    String imageId = 'image_001',
    String specimenId = 'specimen_001',
    String patientId = 'patient_001',
    String prediction = 'normal',
    double confidence = 0.85,
    String reviewStatus = 'pending',
  }) {
    final now = DateTime.now();
    
    return AIAnalysis(
      id: id,
      imageId: imageId,
      specimenId: specimenId,
      patientId: patientId,
      aiModelVersion: AppConstants.landingAIModelVersion,
      prediction: prediction,
      confidence: confidence,
      classificationScores: {
        'normal': prediction == 'normal' ? confidence : 0.2,
        'cin1': prediction == 'cin1' ? confidence : 0.15,
        'cin2': prediction == 'cin2' ? confidence : 0.1,
        'cin3': prediction == 'cin3' ? confidence : 0.05,
        'invasive_carcinoma': prediction == 'invasive_carcinoma' ? confidence : 0.02,
      },
      rawResults: {'model_version': '1.0', 'processing_info': 'sample'},
      analyzedAt: now.subtract(Duration(minutes: 15)),
      analysisId: 'analysis_${now.millisecondsSinceEpoch}',
      processingTimeMs: 3500,
      reviewStatus: reviewStatus,
      finalDiagnosis: prediction,
      imageQualityScore: 8,
      isHighConfidence: confidence >= AppConstants.highConfidenceThreshold,
      createdAt: now,
    );
  }

  /// Create an empty AIAnalysis template for forms
  factory AIAnalysis.empty({
    required String imageId,
    required String specimenId, 
    required String patientId,
  }) {
    final now = DateTime.now();
    
    return AIAnalysis(
      imageId: imageId,
      specimenId: specimenId,
      patientId: patientId,
      aiModelVersion: '',
      prediction: '',
      confidence: 0.0,
      classificationScores: {},
      rawResults: {},
      analyzedAt: now,
      analysisId: '',
      processingTimeMs: 0,
      finalDiagnosis: '',
      imageQualityScore: 5,
      isHighConfidence: false,
      createdAt: now,
    );
  }

  @override
  String toString() {
    return 'AIAnalysis(id: $id, prediction: $prediction, confidence: $confidencePercentage, reviewStatus: $reviewStatus)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AIAnalysis && 
           other.id == id &&
           other.analysisId == analysisId &&
           other.imageId == imageId;
  }

  @override
  int get hashCode {
    return id.hashCode ^ analysisId.hashCode ^ imageId.hashCode;
  }
}