// lib/models/specimen.dart
// Specimen data model for cervical cancer diagnosis workflow

import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';
import '../utils/validators.dart';
import '../utils/date_helper.dart';

class Specimen {
  final String? id;
  final String patientId;
  final String specimenNumber;
  final String specimenType;
  final DateTime collectionDate;
  final String collectionSite;
  final String collectedBy;
  final String referringPhysician;
  final String clinicalHistory;
  final String? macroscopicDescription;
  final String? processingNotes;
  final String priority;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? processedAt;
  final String? processedBy;

  Specimen({
    this.id,
    required this.patientId,
    required this.specimenNumber,
    required this.specimenType,
    required this.collectionDate,
    required this.collectionSite,
    required this.collectedBy,
    required this.referringPhysician,
    required this.clinicalHistory,
    this.macroscopicDescription,
    this.processingNotes,
    required this.priority,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.processedAt,
    this.processedBy,
  });

  // ==========================================================================
  // COMPUTED PROPERTIES
  // ==========================================================================

  /// Get specimen age (time since collection)
  String get age => DateHelper.getSpecimenAge(collectionDate);

  /// Check if specimen is fresh (collected within 24 hours)
  bool get isFresh => DateHelper.isSpecimenFresh(collectionDate, maxHours: 24);

  /// Get freshness status for UI display
  String get freshnessStatus {
    final hours = DateTime.now().difference(collectionDate).inHours;
    if (hours <= 6) return 'Very Fresh';
    if (hours <= 24) return 'Fresh';
    if (hours <= 48) return 'Acceptable';
    return 'Old';
  }

  /// Get freshness color for UI
  String get freshnessColor {
    final hours = DateTime.now().difference(collectionDate).inHours;
    if (hours <= 6) return 'green';
    if (hours <= 24) return 'yellow';
    if (hours <= 48) return 'orange';
    return 'red';
  }

  /// Get processing duration if processed
  String? get processingDuration {
    if (processedAt == null) return null;
    return DateHelper.getProcessingDuration(createdAt, processedAt);
  }

  /// Check if specimen is processed
  bool get isProcessed => processedAt != null;

  /// Get status display name
  String get statusDisplayName {
    switch (status.toLowerCase()) {
      case 'received':
        return 'Received';
      case 'processing':
        return 'Processing';
      case 'staining':
        return 'Staining';
      case 'ready_for_analysis':
        return 'Ready for Analysis';
      case 'analyzed':
        return 'Analyzed';
      case 'reviewed':
        return 'Reviewed';
      case 'reported':
        return 'Reported';
      case 'completed':
        return 'Completed';
      case 'rejected':
        return 'Rejected';
      default:
        return status;
    }
  }

  /// Get priority display name with urgency indicator
  String get priorityDisplayName {
    switch (priority.toLowerCase()) {
      case 'routine':
        return 'Routine';
      case 'urgent':
        return 'Urgent ⚠️';
      case 'stat':
        return 'STAT 🔴';
      case 'research':
        return 'Research 📊';
      case 'quality_control':
        return 'QC ✓';
      default:
        return priority;
    }
  }

  /// Check if specimen requires urgent processing
  bool get isUrgent => ['urgent', 'stat'].contains(priority.toLowerCase());

  /// Get specimen type display name
  String get specimenTypeDisplayName {
    switch (specimenType.toLowerCase()) {
      case 'cervical_biopsy':
        return 'Cervical Biopsy';
      case 'pap_smear':
        return 'Pap Smear';
      case 'endocervical_curettage':
        return 'Endocervical Curettage';
      case 'cone_biopsy':
        return 'Cone Biopsy';
      case 'leep_specimen':
        return 'LEEP Specimen';
      case 'hysterectomy_specimen':
        return 'Hysterectomy Specimen';
      case 'liquid_based_cytology':
        return 'Liquid Based Cytology';
      case 'cervical_scraping':
        return 'Cervical Scraping';
      default:
        return specimenType.replaceAll('_', ' ').split(' ')
            .map((word) => word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1)}' : '')
            .join(' ');
    }
  }

  /// Get collection site display name
  String get collectionSiteDisplayName {
    switch (collectionSite.toLowerCase()) {
      case 'cervix':
        return 'Cervix';
      case 'endocervix':
        return 'Endocervix';
      case 'transformation_zone':
        return 'Transformation Zone';
      case 'ectocervix':
        return 'Ectocervix';
      case 'cervical_canal':
        return 'Cervical Canal';
      case 'posterior_fornix':
        return 'Posterior Fornix';
      case 'anterior_fornix':
        return 'Anterior Fornix';
      case 'lateral_fornix':
        return 'Lateral Fornix';
      default:
        return collectionSite.replaceAll('_', ' ').split(' ')
            .map((word) => word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1)}' : '')
            .join(' ');
    }
  }

  /// Get workflow progress percentage
  double get progressPercentage {
    const statusOrder = [
      'received',
      'processing', 
      'staining',
      'ready_for_analysis',
      'analyzed',
      'reviewed',
      'reported',
      'completed'
    ];
    
    final currentIndex = statusOrder.indexOf(status.toLowerCase());
    if (currentIndex == -1) return 0.0;
    
    return (currentIndex + 1) / statusOrder.length;
  }

  // ==========================================================================
  // VALIDATION METHODS
  // ==========================================================================

  /// Validate all specimen data
  Map<String, String?> validate() {
    final errors = <String, String?>{};

    // Required field validations
    if (!Validators.isNotEmpty(patientId)) {
      errors['patientId'] = 'Patient ID is required';
    }

    if (!Validators.isValidSpecimenNumber(specimenNumber)) {
      errors['specimenNumber'] = 'Invalid specimen number format';
    }

    if (!Validators.isNotEmpty(specimenType)) {
      errors['specimenType'] = 'Specimen type is required';
    }

    if (!Validators.isNotEmpty(collectionSite)) {
      errors['collectionSite'] = 'Collection site is required';
    }

    if (!Validators.isNotEmpty(collectedBy)) {
      errors['collectedBy'] = 'Collected by field is required';
    }

    if (!Validators.isNotEmpty(referringPhysician)) {
      errors['referringPhysician'] = 'Referring physician is required';
    }

    if (!Validators.isValidClinicalHistory(clinicalHistory)) {
      errors['clinicalHistory'] = 'Clinical history must be at least 10 characters';
    }

    if (!Validators.isNotEmpty(priority)) {
      errors['priority'] = 'Priority level is required';
    }

    if (!Validators.isNotEmpty(status)) {
      errors['status'] = 'Status is required';
    }

    // Date validations
    final now = DateTime.now();
    if (collectionDate.isAfter(now)) {
      errors['collectionDate'] = 'Collection date cannot be in the future';
    }

    // Check if specimen is too old for reliable analysis
    final ageInDays = now.difference(collectionDate).inDays;
    if (ageInDays > 7) {
      errors['collectionDate'] = 'Specimen is very old (${ageInDays} days). Quality may be compromised.';
    }

    // Optional field validations
    if (macroscopicDescription != null && 
        !Validators.isValidLength(macroscopicDescription, 5, 500)) {
      errors['macroscopicDescription'] = 'Macroscopic description must be 5-500 characters';
    }

    if (processingNotes != null && 
        !Validators.isValidProcessingNotes(processingNotes)) {
      errors['processingNotes'] = 'Processing notes are too long';
    }

    return errors;
  }

  /// Check if specimen data is valid
  bool get isValid => validate().isEmpty;

  /// Get validation error summary
  String? get validationSummary {
    final errors = validate();
    if (errors.isEmpty) return null;
    
    return errors.values
        .where((error) => error != null)
        .join(', ');
  }

  // ==========================================================================
  // STATUS WORKFLOW METHODS
  // ==========================================================================

  /// Get next possible statuses based on current status
  List<String> getNextPossibleStatuses() {
    switch (status.toLowerCase()) {
      case 'received':
        return ['processing', 'rejected'];
      case 'processing':
        return ['staining', 'rejected'];
      case 'staining':
        return ['ready_for_analysis', 'processing'];
      case 'ready_for_analysis':
        return ['analyzed', 'processing'];
      case 'analyzed':
        return ['reviewed', 'ready_for_analysis'];
      case 'reviewed':
        return ['reported', 'analyzed'];
      case 'reported':
        return ['completed', 'reviewed'];
      case 'completed':
        return []; // Final status
      case 'rejected':
        return ['received']; // Can be re-processed
      default:
        return [];
    }
  }

  /// Check if status transition is valid
  bool canTransitionTo(String newStatus) {
    return getNextPossibleStatuses().contains(newStatus.toLowerCase());
  }

  /// Get workflow step description
  String getWorkflowStepDescription() {
    switch (status.toLowerCase()) {
      case 'received':
        return 'Specimen received and logged into system';
      case 'processing':
        return 'Specimen is being processed for examination';
      case 'staining':
        return 'Histological staining in progress';
      case 'ready_for_analysis':
        return 'Ready for microscopic analysis';
      case 'analyzed':
        return 'Initial analysis completed, pending review';
      case 'reviewed':
        return 'Analysis reviewed by pathologist';
      case 'reported':
        return 'Final report generated';
      case 'completed':
        return 'Workflow completed';
      case 'rejected':
        return 'Specimen rejected - unsuitable for analysis';
      default:
        return 'Unknown status';
    }
  }

  // ==========================================================================
  // FIRESTORE SERIALIZATION
  // ==========================================================================

  /// Convert Specimen object to Map for Firestore storage
  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'specimenNumber': specimenNumber,
      'specimenType': specimenType,
      'collectionDate': Timestamp.fromDate(collectionDate),
      'collectionSite': collectionSite,
      'collectedBy': collectedBy,
      'referringPhysician': referringPhysician,
      'clinicalHistory': clinicalHistory,
      'macroscopicDescription': macroscopicDescription,
      'processingNotes': processingNotes,
      'priority': priority,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'processedAt': processedAt != null ? Timestamp.fromDate(processedAt!) : null,
      'processedBy': processedBy,
      
      // Additional computed fields for queries
      'isUrgent': isUrgent,
      'isFresh': isFresh,
      'ageInHours': DateTime.now().difference(collectionDate).inHours,
      'progressPercentage': progressPercentage,
      'specimenTypeDisplay': specimenTypeDisplayName,
      'statusDisplay': statusDisplayName,
      'searchTerms': _generateSearchTerms(),
    };
  }

  /// Create Specimen object from Firestore document
  factory Specimen.fromMap(Map<String, dynamic> map, String documentId) {
    return Specimen(
      id: documentId,
      patientId: map['patientId']?.toString() ?? '',
      specimenNumber: map['specimenNumber']?.toString() ?? '',
      specimenType: map['specimenType']?.toString() ?? '',
      collectionDate: _parseTimestamp(map['collectionDate']),
      collectionSite: map['collectionSite']?.toString() ?? '',
      collectedBy: map['collectedBy']?.toString() ?? '',
      referringPhysician: map['referringPhysician']?.toString() ?? '',
      clinicalHistory: map['clinicalHistory']?.toString() ?? '',
      macroscopicDescription: map['macroscopicDescription']?.toString(),
      processingNotes: map['processingNotes']?.toString(),
      priority: map['priority']?.toString() ?? 'routine',
      status: map['status']?.toString() ?? 'received',
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseTimestamp(map['updatedAt']) : null,
      processedAt: map['processedAt'] != null ? _parseTimestamp(map['processedAt']) : null,
      processedBy: map['processedBy']?.toString(),
    );
  }

  /// Create Specimen from Firestore DocumentSnapshot
  factory Specimen.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return Specimen.fromMap(data, snapshot.id);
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
    
    // Specimen identifiers
    terms.add(specimenNumber.toLowerCase());
    terms.add(patientId.toLowerCase());
    
    // Personnel
    terms.add(collectedBy.toLowerCase());
    terms.add(referringPhysician.toLowerCase());
    if (processedBy != null) terms.add(processedBy!.toLowerCase());
    
    // Specimen details
    terms.add(specimenType.toLowerCase());
    terms.add(collectionSite.toLowerCase());
    terms.add(priority.toLowerCase());
    terms.add(status.toLowerCase());
    
    // Date-based search terms
    terms.add(DateHelper.formatDate(collectionDate));
    terms.add(DateHelper.formatDate(createdAt));
    
    // Remove duplicates and empty strings
    return terms.where((term) => term.isNotEmpty).toSet().toList();
  }

  // ==========================================================================
  // COPY AND UPDATE METHODS
  // ==========================================================================

  /// Create a copy of Specimen with updated fields
  Specimen copyWith({
    String? id,
    String? patientId,
    String? specimenNumber,
    String? specimenType,
    DateTime? collectionDate,
    String? collectionSite,
    String? collectedBy,
    String? referringPhysician,
    String? clinicalHistory,
    String? macroscopicDescription,
    String? processingNotes,
    String? priority,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? processedAt,
    String? processedBy,
  }) {
    return Specimen(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      specimenNumber: specimenNumber ?? this.specimenNumber,
      specimenType: specimenType ?? this.specimenType,
      collectionDate: collectionDate ?? this.collectionDate,
      collectionSite: collectionSite ?? this.collectionSite,
      collectedBy: collectedBy ?? this.collectedBy,
      referringPhysician: referringPhysician ?? this.referringPhysician,
      clinicalHistory: clinicalHistory ?? this.clinicalHistory,
      macroscopicDescription: macroscopicDescription ?? this.macroscopicDescription,
      processingNotes: processingNotes ?? this.processingNotes,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      processedAt: processedAt ?? this.processedAt,
      processedBy: processedBy ?? this.processedBy,
    );
  }

  /// Update status with timestamp
  Specimen withStatus(String newStatus, {String? processedBy}) {
    final now = DateTime.now();
    return copyWith(
      status: newStatus,
      updatedAt: now,
      processedAt: now,
      processedBy: processedBy,
    );
  }

  /// Mark as processed with current timestamp
  Specimen markAsProcessed(String processedBy) {
    return copyWith(
      processedAt: DateTime.now(),
      processedBy: processedBy,
      updatedAt: DateTime.now(),
    );
  }

  // ==========================================================================
  // COMPARISON AND EQUALITY
  // ==========================================================================

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Specimen &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          specimenNumber == other.specimenNumber &&
          patientId == other.patientId;

  @override
  int get hashCode =>
      id.hashCode ^
      specimenNumber.hashCode ^
      patientId.hashCode;

  @override
  String toString() {
    return 'Specimen(id: $id, number: $specimenNumber, type: $specimenType, status: $status, age: $age)';
  }

  // ==========================================================================
  // FACTORY CONSTRUCTORS FOR TESTING
  // ==========================================================================

  /// Create a test Specimen with minimal required fields
  factory Specimen.test({
    String? id,
    String patientId = 'patient_001',
    String? specimenNumber,
    String specimenType = 'cervical_biopsy',
    String status = 'received',
    String priority = 'routine',
  }) {
    final now = DateTime.now();
    
    return Specimen(
      id: id,
      patientId: patientId,
      specimenNumber: specimenNumber ?? AppConstants.generateSpecimenNumber(),
      specimenType: specimenType,
      collectionDate: now.subtract(Duration(hours: 2)),
      collectionSite: 'cervix',
      collectedBy: 'Dr. Test Collector',
      referringPhysician: 'Dr. Test Physician',
      clinicalHistory: 'Test clinical history for specimen validation',
      priority: priority,
      status: status,
      createdAt: now,
    );
  }

  /// Create an empty Specimen template for forms
  factory Specimen.empty({required String patientId}) {
    final now = DateTime.now();
    
    return Specimen(
      patientId: patientId,
      specimenNumber: '',
      specimenType: '',
      collectionDate: now,
      collectionSite: '',
      collectedBy: '',
      referringPhysician: '',
      clinicalHistory: '',
      priority: 'routine',
      status: 'received',
      createdAt: now,
    );
  }
}