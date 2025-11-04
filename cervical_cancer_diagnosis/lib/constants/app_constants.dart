// lib/constants/app_constants.dart
// Application-wide constants and configuration

class AppConstants {
  // ==========================================================================
  // APP INFORMATION
  // ==========================================================================
  
  static const String appName = 'Cervical Cancer Diagnosis Platform';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'AI-powered cervical cancer diagnosis platform for Southwestern Uganda';
  
  // Developer Information
  static const String developerName = 'Mbarara University Research Team';
  static const String developerEmail = 'research@must.ac.ug';
  static const String supportEmail = 'support@cervicalcancer.ug';

  // ==========================================================================
  // FIREBASE CONFIGURATION
  // ==========================================================================
  
  // Firestore Collection Names
  static const String patientsCollection = 'patients';
  static const String specimensCollection = 'specimens';
  static const String imagesCollection = 'images';
  static const String aiAnalysesCollection = 'ai_analyses';
  static const String notificationsCollection = 'notifications';
  static const String analyticsCollection = 'analytics';
  static const String systemConfigCollection = 'system_config';
  static const String auditLogCollection = 'audit_logs';
  
  // Firebase Storage Paths
  static const String imagesStoragePath = 'images';
  static const String patientsStoragePath = 'patients';
  static const String specimensStoragePath = 'specimens';
  static const String thumbnailsStoragePath = 'thumbnails';
  static const String processedStoragePath = 'processed';
  
  // Firestore Settings
  static const int firestoreTimeout = 30; // seconds
  static const int maxRetries = 3;
  static const bool enableOfflinePersistence = true;

  // ==========================================================================
  // AI/ML CONFIGURATION
  // ==========================================================================
  
  // Landing AI Configuration (Update these with your actual values)
  static const String landingAIBaseUrl = 'https://app.landing.ai/inference/v1/predict';
  static const String landingAIEndpointId = 'YOUR_ENDPOINT_ID'; // Replace with actual endpoint ID
  static const String landingAIApiKey = 'YOUR_API_KEY'; // Replace with actual API key
  static const String landingAIModelVersion = 'v1.0';
  static const String landingAIModelName = 'cervical-cancer-classifier';
  
  // AI Processing Settings
  static const int aiAnalysisTimeout = 120; // seconds
  static const double aiConfidenceThreshold = 0.6; // Minimum confidence for valid results
  static const double highConfidenceThreshold = 0.8; // High confidence threshold
  static const int maxImageSizeForAI = 10 * 1024 * 1024; // 10MB
  static const List<String> supportedAIImageFormats = ['jpg', 'jpeg', 'png', 'tiff'];

  // ==========================================================================
  // IMAGE PROCESSING CONFIGURATION
  // ==========================================================================
  
  // Image Size Limits
  static const int maxImageSize = 50 * 1024 * 1024; // 50MB original file
  static const int maxThumbnailSize = 500 * 1024; // 500KB thumbnail
  static const int thumbnailWidth = 300;
  static const int thumbnailHeight = 300;
  
  // Image Quality Settings
  static const int imageCompressionQuality = 85; // 0-100
  static const int thumbnailCompressionQuality = 75; // 0-100
  
  // Supported Image Formats
  static const List<String> supportedImageFormats = [
    'jpg', 'jpeg', 'png', 'tiff', 'bmp', 'webp'
  ];
  
  // Image Metadata
  static const List<String> requiredImageMetadata = [
    'fileName', 'fileSize', 'fileType', 'resolution', 'captureDate'
  ];

  // ==========================================================================
  // NETWORK CONFIGURATION
  // ==========================================================================
  
  // HTTP Settings
  static const int httpTimeout = 30; // seconds
  static const int connectionTimeout = 15; // seconds
  static const int receiveTimeout = 30; // seconds
  static const int maxRedirects = 5;
  
  // Retry Settings
  static const int networkMaxRetries = 3;
  static const int retryDelaySeconds = 2;
  static const List<int> retryStatusCodes = [408, 429, 500, 502, 503, 504];

  // ==========================================================================
  // VALIDATION RULES
  // ==========================================================================
  
  // Patient Validation
  static const int minPatientAge = 0;
  static const int maxPatientAge = 150;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;
  static const int phoneNumberLength = 13; // +256XXXXXXXXX
  
  // Specimen Validation
  static const int minSpecimenNumberLength = 5;
  static const int maxSpecimenNumberLength = 50;
  static const int maxClinicalHistoryLength = 1000;
  static const int maxProcessingNotesLength = 500;
  
  // File Validation
  static const List<String> prohibitedFileExtensions = [
    'exe', 'bat', 'com', 'scr', 'pif', 'jar'
  ];

  // ==========================================================================
  // UI CONFIGURATION
  // ==========================================================================
  
  // Animation Durations
  static const int shortAnimationDuration = 300; // milliseconds
  static const int mediumAnimationDuration = 500; // milliseconds
  static const int longAnimationDuration = 800; // milliseconds
  
  // Loading States
  static const int loadingTimeout = 10; // seconds
  static const int minLoadingDisplay = 500; // milliseconds (minimum loading time to display)
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  static const int infiniteScrollThreshold = 5; // items from bottom
  
  // Form Settings
  static const int autoSaveInterval = 30; // seconds
  static const int formValidationDelay = 500; // milliseconds
  static const bool enableAutoComplete = true;

  // ==========================================================================
  // NOTIFICATION CONFIGURATION
  // ==========================================================================
  
  // Notification Types
  static const String notificationTypeAnalysisComplete = 'analysis_complete';
  static const String notificationTypeReviewNeeded = 'review_needed';
  static const String notificationTypeUrgentCase = 'urgent_case';
  static const String notificationTypeSystemAlert = 'system_alert';
  static const String notificationTypeNewPatient = 'new_patient';
  
  // Notification Settings
  static const int notificationRetentionDays = 30;
  static const int maxNotificationsPerUser = 100;
  static const bool enablePushNotifications = true;
  static const bool enableEmailNotifications = false; // Disable until email service added
  
  // Notification Priorities
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityUrgent = 'urgent';

  // ==========================================================================
  // ANALYTICS & REPORTING
  // ==========================================================================
  
  // Analytics Collection
  static const bool enableAnalytics = true;
  static const bool enableCrashReporting = true;
  static const bool enablePerformanceTracking = true;
  
  // Data Retention
  static const int analyticsRetentionDays = 365; // 1 year
  static const int auditLogRetentionDays = 2555; // 7 years (medical records requirement)
  static const int imageRetentionDays = 1825; // 5 years
  
  // Reporting Intervals
  static const int dailyReportHour = 6; // 6 AM
  static const int weeklyReportDay = 1; // Monday
  static const int monthlyReportDay = 1; // 1st of month

  // ==========================================================================
  // SECURITY CONFIGURATION
  // ==========================================================================
  
  // Session Management
  static const int sessionTimeoutMinutes = 30;
  static const int maxConcurrentSessions = 3;
  static const bool enableSessionTracking = true;
  
  // Data Encryption
  static const bool encryptSensitiveData = true;
  static const bool enableDataMasking = true;
  static const List<String> sensitiveFields = [
    'contactNumber', 'nextOfKinContactNumber', 'ipNumber', 'opNumber'
  ];
  
  // Audit Requirements
  static const bool enableAuditLogging = true;
  static const List<String> auditableActions = [
    'patient_created', 'patient_updated', 'patient_viewed',
    'specimen_created', 'specimen_updated', 'specimen_analyzed',
    'analysis_reviewed', 'analysis_approved', 'report_generated'
  ];

  // ==========================================================================
  // MEDICAL COMPLIANCE
  // ==========================================================================
  
  // Data Protection Compliance
  static const bool gdprCompliant = true;
  static const bool hipaaCompliant = false; // Update if required
  static const bool localComplianceUganda = true;
  
  // Medical Record Requirements
  static const int medicalRecordRetentionYears = 7;
  static const bool requirePatientConsent = true;
  static const bool enableDataAnonymization = true;
  
  // Quality Assurance
  static const double minimumAIAccuracy = 0.85; // 85% minimum accuracy
  static const int requiredHumanReviews = 2; // For high-risk cases
  static const bool enableSecondOpinion = true;

  // ==========================================================================
  // REGIONAL SETTINGS (UGANDA)
  // ==========================================================================
  
  // Localization
  static const String defaultLanguage = 'en'; // English
  static const String defaultCountry = 'UG'; // Uganda
  static const String defaultTimezone = 'Africa/Kampala';
  static const String defaultCurrency = 'UGX'; // Uganda Shillings
  
  // Regional Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String phoneNumberFormat = '+256XXXXXXXXX';
  
  // Healthcare System Integration
  static const String nationalHealthSystemId = 'UG-NHS';
  static const bool integrateWithNHIS = false; // Future integration
  static const bool enableCrossHospitalData = false; // Future feature

  // ==========================================================================
  // DEVELOPMENT & DEBUG SETTINGS
  // ==========================================================================
  
  // Debug Flags (Set to false in production)
  static const bool enableDebugMode = true;
  static const bool enableVerboseLogging = true;
  static const bool enableTestData = true;
  static const bool skipAIAnalysisInTest = false;
  
  // Performance Monitoring
  static const bool enablePerformanceProfiling = true;
  static const int performanceSampleRate = 10; // Percentage
  static const bool enableMemoryProfiling = false;
  
  // Test Configuration
  static const String testPatientPrefix = 'TEST_';
  static const String testSpecimenPrefix = 'SPEC_TEST_';
  static const int maxTestRecords = 100;

  // ==========================================================================
  // ERROR MESSAGES & USER FEEDBACK
  // ==========================================================================
  
  // Generic Error Messages
  static const String genericErrorMessage = 'An unexpected error occurred. Please try again.';
  static const String networkErrorMessage = 'Network connection error. Please check your internet connection.';
  static const String serverErrorMessage = 'Server temporarily unavailable. Please try again later.';
  static const String validationErrorMessage = 'Please check the highlighted fields and try again.';
  
  // Success Messages
  static const String patientCreatedMessage = 'Patient registered successfully!';
  static const String specimenCreatedMessage = 'Specimen recorded successfully!';
  static const String analysisCompleteMessage = 'AI analysis completed successfully!';
  static const String reviewSubmittedMessage = 'Review submitted successfully!';
  
  // AI-specific Messages
  static const String aiProcessingMessage = 'AI analysis in progress. This may take a few minutes...';
  static const String aiSuccessMessage = 'AI analysis completed. Please review the results.';
  static const String aiErrorMessage = 'AI analysis failed. Please try again or contact support.';
  static const String lowConfidenceMessage = 'AI confidence is low. Human review strongly recommended.';

  // ==========================================================================
  // FEATURE FLAGS
  // ==========================================================================
  
  // Core Features
  static const bool enablePatientManagement = true;
  static const bool enableSpecimenTracking = true;
  static const bool enableImageCapture = true;
  static const bool enableAIAnalysis = true;
  static const bool enableHumanReview = true;
  
  // Advanced Features (Future)
  static const bool enableMultiLanguage = false;
  static const bool enableOfflineMode = false;
  static const bool enableDataSync = false;
  static const bool enableAdvancedReports = false;
  static const bool enableAPIIntegration = false;
  
  // Experimental Features
  static const bool enableBetaFeatures = false;
  static const bool enableExperimentalAI = false;
  static const bool enableAdvancedAnalytics = false;

  // ==========================================================================
  // UTILITY METHODS
  // ==========================================================================
  
  // Get full storage path for images
  static String getImageStoragePath(String patientId, String specimenId) {
    return '$imagesStoragePath/$patientsStoragePath/$patientId/$specimensStoragePath/$specimenId';
  }
  
  // Get thumbnail storage path
  static String getThumbnailStoragePath(String patientId, String specimenId) {
    return '${getImageStoragePath(patientId, specimenId)}/$thumbnailsStoragePath';
  }
  
  // Check if image format is supported for AI analysis
  static bool isAISupportedFormat(String fileExtension) {
    return supportedAIImageFormats.contains(fileExtension.toLowerCase());
  }
  
  // Check if file size is within AI limits
  static bool isValidAIImageSize(int fileSize) {
    return fileSize <= maxImageSizeForAI;
  }
  
  // Get confidence level string from double value
  static String getConfidenceLevel(double confidence) {
    if (confidence >= highConfidenceThreshold) return 'high';
    if (confidence >= aiConfidenceThreshold) return 'medium';
    return 'low';
  }
  
  // Check if retry is needed for HTTP status code
  static bool shouldRetryForStatusCode(int statusCode) {
    return retryStatusCodes.contains(statusCode);
  }
  
  // Generate unique specimen number
  static String generateSpecimenNumber() {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final timestamp = now.millisecondsSinceEpoch.toString().substring(8); // Last 5 digits
    
    return 'SPEC-$year$month$day-$timestamp';
  }
  
  // Validate Uganda phone number format
  static bool isValidUgandaPhoneNumber(String phone) {
    final regex = RegExp(r'^\+256[7-9]\d{8}$');
    return regex.hasMatch(phone);
  }
  
  // Get app version with build info
  static String get fullAppVersion {
    return enableDebugMode ? '$appVersion-debug' : appVersion;
  }
  // Storage Configuration
static const String storageImagesPath = 'images';
static const String storageThumbnailsPath = 'thumbnails';
static const String storageProcessedPath = 'processed';
}