// lib/utils/validators.dart
// Input validation utilities for the cervical cancer diagnosis app

import '../constants/app_constants.dart';

class Validators {
  // ==========================================================================
  // BASIC VALIDATION METHODS
  // ==========================================================================

  /// Check if a value is not null and not empty
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  /// Check if a value is null or empty
  static bool isEmpty(String? value) {
    return !isNotEmpty(value);
  }

  /// Validate string length within range
  static bool isValidLength(String? value, int minLength, [int? maxLength]) {
    if (value == null) return false;
    final length = value.trim().length;
    if (length < minLength) return false;
    if (maxLength != null && length > maxLength) return false;
    return true;
  }

  // ==========================================================================
  // NAME VALIDATION
  // ==========================================================================

  /// Validate human names (first name, surname, next of kin name)
  static bool isValidName(String? name) {
    if (!isNotEmpty(name)) return false;
    
    final trimmedName = name!.trim();
    
    // Check length
    if (!isValidLength(trimmedName, AppConstants.minNameLength, AppConstants.maxNameLength)) {
      return false;
    }
    
    // Check for valid name characters (letters, spaces, hyphens, apostrophes)
    final nameRegex = RegExp(r"^[a-zA-Z\s\-'\.]+$");
    if (!nameRegex.hasMatch(trimmedName)) return false;
    
    // Ensure it's not just spaces or special characters
    final alphaRegex = RegExp(r'[a-zA-Z]');
    if (!alphaRegex.hasMatch(trimmedName)) return false;
    
    return true;
  }

  /// Get name validation error message
  static String? getNameValidationError(String? name, String fieldName) {
    if (isEmpty(name)) {
      return '$fieldName is required';
    }
    
    if (!isValidLength(name, AppConstants.minNameLength, AppConstants.maxNameLength)) {
      return '$fieldName must be between ${AppConstants.minNameLength} and ${AppConstants.maxNameLength} characters';
    }
    
    final nameRegex = RegExp(r"^[a-zA-Z\s\-'\.]+$");
    if (!nameRegex.hasMatch(name!.trim())) {
      return '$fieldName can only contain letters, spaces, hyphens, and apostrophes';
    }
    
    final alphaRegex = RegExp(r'[a-zA-Z]');
    if (!alphaRegex.hasMatch(name.trim())) {
      return '$fieldName must contain at least one letter';
    }
    
    return null;
  }

  // ==========================================================================
  // AGE VALIDATION
  // ==========================================================================

  /// Validate age within realistic human range
  static bool isValidAge(int? age) {
    if (age == null) return false;
    return age >= AppConstants.minPatientAge && age <= AppConstants.maxPatientAge;
  }

  /// Get age validation error message
  static String? getAgeValidationError(int? age) {
    if (age == null) {
      return 'Age is required';
    }
    
    if (age < AppConstants.minPatientAge || age > AppConstants.maxPatientAge) {
      return 'Age must be between ${AppConstants.minPatientAge} and ${AppConstants.maxPatientAge} years';
    }
    
    return null;
  }

  /// Validate age against date of birth
  static bool isAgeConsistentWithDateOfBirth(int age, DateTime dateOfBirth) {
    final calculatedAge = _calculateAge(dateOfBirth);
    return age == calculatedAge;
  }

  /// Calculate age from date of birth
  static int _calculateAge(DateTime dateOfBirth) {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    
    if (now.month < dateOfBirth.month || 
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    
    return age;
  }

  // ==========================================================================
  // PHONE NUMBER VALIDATION (UGANDA SPECIFIC)
  // ==========================================================================

  /// Validate Uganda phone number format
  static bool isValidUgandanPhoneNumber(String? phoneNumber) {
    if (!isNotEmpty(phoneNumber)) return false;
    
    final phone = phoneNumber!.trim();
    
    // Uganda phone number formats:
    // +256XXXXXXXXX (international format)
    // 0XXXXXXXXX (local format starting with 0)
    // Must be followed by 7, 8, or 9 for mobile numbers
    
    // International format: +256[789]XXXXXXXX
    final internationalRegex = RegExp(r'^\+256[789]\d{8}$');
    if (internationalRegex.hasMatch(phone)) return true;
    
    // Local format: 0[789]XXXXXXXX  
    final localRegex = RegExp(r'^0[789]\d{8}$');
    if (localRegex.hasMatch(phone)) return true;
    
    return false;
  }

  /// Get phone number validation error message
  static String? getPhoneValidationError(String? phoneNumber, String fieldName) {
    if (isEmpty(phoneNumber)) {
      return '$fieldName is required';
    }
    
    if (!isValidUgandanPhoneNumber(phoneNumber)) {
      return '$fieldName must be a valid Uganda phone number (+256XXXXXXXXX or 0XXXXXXXXX)';
    }
    
    return null;
  }

  /// Convert local phone format to international format
  static String? formatPhoneToInternational(String? phoneNumber) {
    if (!isValidUgandanPhoneNumber(phoneNumber)) return phoneNumber;
    
    final phone = phoneNumber!.trim();
    
    // Already in international format
    if (phone.startsWith('+256')) return phone;
    
    // Convert local format to international
    if (phone.startsWith('0')) {
      return '+256${phone.substring(1)}';
    }
    
    return phoneNumber;
  }

  // ==========================================================================
  // DATE VALIDATION
  // ==========================================================================

  /// Validate date of birth (not in future, reasonable age range)
  static bool isValidDateOfBirth(DateTime? dateOfBirth) {
    if (dateOfBirth == null) return false;
    
    final now = DateTime.now();
    
    // Cannot be in the future
    if (dateOfBirth.isAfter(now)) return false;
    
    // Calculate age and check if it's reasonable
    final age = _calculateAge(dateOfBirth);
    return isValidAge(age);
  }

  /// Get date of birth validation error message
  static String? getDateOfBirthValidationError(DateTime? dateOfBirth) {
    if (dateOfBirth == null) {
      return 'Date of birth is required';
    }
    
    final now = DateTime.now();
    
    if (dateOfBirth.isAfter(now)) {
      return 'Date of birth cannot be in the future';
    }
    
    final age = _calculateAge(dateOfBirth);
    if (!isValidAge(age)) {
      return 'Date of birth results in invalid age ($age years)';
    }
    
    return null;
  }

  // ==========================================================================
  // MEDICAL RECORD VALIDATION
  // ==========================================================================

  /// Validate specimen number format
  static bool isValidSpecimenNumber(String? specimenNumber) {
    if (!isNotEmpty(specimenNumber)) return false;
    
    final number = specimenNumber!.trim();
    
    // Check length
    if (!isValidLength(number, AppConstants.minSpecimenNumberLength, AppConstants.maxSpecimenNumberLength)) {
      return false;
    }
    
    // Must contain alphanumeric characters and allowed special characters
    final specimenRegex = RegExp(r'^[A-Z0-9\-_]+$');
    return specimenRegex.hasMatch(number.toUpperCase());
  }

  /// Validate hospital unit selection
  static bool isValidHospitalUnit(String? unit) {
    return isNotEmpty(unit);
  }

  /// Validate ward designation
  static bool isValidWard(String? ward) {
    return isNotEmpty(ward);
  }

  /// Validate patient number (IP or OP)
  static bool isValidPatientNumber(String? patientNumber) {
    if (!isNotEmpty(patientNumber)) return false;
    
    final number = patientNumber!.trim();
    
    // Must be alphanumeric, can contain common separators
    final patientNumberRegex = RegExp(r'^[A-Z0-9\-_/]+$');
    return patientNumberRegex.hasMatch(number.toUpperCase()) && number.length >= 3;
  }

  // ==========================================================================
  // GEOGRAPHIC VALIDATION (UGANDA SPECIFIC)
  // ==========================================================================

  /// Validate district name (must not be empty for Uganda)
  static bool isValidDistrict(String? district) {
    return isNotEmpty(district);
  }

  /// Validate county name
  static bool isValidCounty(String? county) {
    return isNotEmpty(county);
  }

  /// Validate sub-county name
  static bool isValidSubCounty(String? subCounty) {
    return isNotEmpty(subCounty);
  }

  /// Validate village name
  static bool isValidVillage(String? village) {
    return isNotEmpty(village);
  }

  // ==========================================================================
  // DROPDOWN SELECTION VALIDATION
  // ==========================================================================

  /// Validate dropdown selection (not null, not empty)
  static bool isValidDropdownSelection(String? selection) {
    return isNotEmpty(selection);
  }

  /// Get dropdown validation error message
  static String? getDropdownValidationError(String? selection, String fieldName) {
    if (isEmpty(selection)) {
      return 'Please select a $fieldName';
    }
    return null;
  }

  // ==========================================================================
  // TEXT FIELD VALIDATION
  // ==========================================================================

  /// Validate clinical history text
  static bool isValidClinicalHistory(String? history) {
    if (isEmpty(history)) return false;
    return isValidLength(history, 10, AppConstants.maxClinicalHistoryLength);
  }

  /// Validate processing notes
  static bool isValidProcessingNotes(String? notes) {
    if (isEmpty(notes)) return true; // Optional field
    return isValidLength(notes, 1, AppConstants.maxProcessingNotesLength);
  }

  /// Get text validation error message
  static String? getTextValidationError(String? text, String fieldName, int minLength, int maxLength, {bool required = true}) {
    if (isEmpty(text)) {
      return required ? '$fieldName is required' : null;
    }
    
    if (!isValidLength(text, minLength, maxLength)) {
      return '$fieldName must be between $minLength and $maxLength characters';
    }
    
    return null;
  }

  // ==========================================================================
  // FILE VALIDATION
  // ==========================================================================

  /// Validate image file extension
  static bool isValidImageExtension(String? fileName) {
    if (!isNotEmpty(fileName)) return false;
    
    final extension = fileName!.split('.').last.toLowerCase();
    return AppConstants.supportedImageFormats.contains(extension);
  }

  /// Validate file size
  static bool isValidFileSize(int? fileSize, int maxSize) {
    if (fileSize == null) return false;
    return fileSize > 0 && fileSize <= maxSize;
  }

  /// Check if file is safe (not in prohibited list)
  static bool isSafeFileExtension(String? fileName) {
    if (!isNotEmpty(fileName)) return false;
    
    final extension = fileName!.split('.').last.toLowerCase();
    return !AppConstants.prohibitedFileExtensions.contains(extension);
  }

  // ==========================================================================
  // COMPREHENSIVE VALIDATION METHODS
  // ==========================================================================

  /// Validate complete patient data and return all errors
  static Map<String, String> validatePatientData({
    String? firstName,
    String? surname,
    int? age,
    DateTime? dateOfBirth,
    String? sex,
    String? village,
    String? contactNumber,
    String? nextOfKinName,
    String? nextOfKinRelationship,
    String? nextOfKinContactNumber,
    String? tribe,
    String? race,
    String? hospital,
    String? unit,
    String? ward,
    String? ipNumber,
    String? opNumber,
    String? subCounty,
    String? county,
    String? district,
  }) {
    final errors = <String, String>{};

    // Name validation
    final firstNameError = getNameValidationError(firstName, 'First name');
    if (firstNameError != null) errors['firstName'] = firstNameError;
    
    final surnameError = getNameValidationError(surname, 'Surname');
    if (surnameError != null) errors['surname'] = surnameError;
    
    final nextOfKinError = getNameValidationError(nextOfKinName, 'Next of kin name');
    if (nextOfKinError != null) errors['nextOfKinName'] = nextOfKinError;

    // Age validation
    final ageError = getAgeValidationError(age);
    if (ageError != null) errors['age'] = ageError;

    // Date of birth validation
    final dobError = getDateOfBirthValidationError(dateOfBirth);
    if (dobError != null) errors['dateOfBirth'] = dobError;

    // Age consistency check
    if (age != null && dateOfBirth != null && !isAgeConsistentWithDateOfBirth(age, dateOfBirth)) {
      errors['ageConsistency'] = 'Age does not match date of birth';
    }

    // Phone number validation
    final phoneError = getPhoneValidationError(contactNumber, 'Contact number');
    if (phoneError != null) errors['contactNumber'] = phoneError;
    
    final nextOfKinPhoneError = getPhoneValidationError(nextOfKinContactNumber, 'Next of kin contact');
    if (nextOfKinPhoneError != null) errors['nextOfKinContactNumber'] = nextOfKinPhoneError;

    // Required dropdown validations
    if (isEmpty(sex)) errors['sex'] = 'Please select sex';
    if (isEmpty(tribe)) errors['tribe'] = 'Please select tribe';
    if (isEmpty(race)) errors['race'] = 'Please select race';
    if (isEmpty(nextOfKinRelationship)) errors['nextOfKinRelationship'] = 'Please select relationship';
    if (isEmpty(hospital)) errors['hospital'] = 'Please select hospital';
    if (isEmpty(unit)) errors['unit'] = 'Please select hospital unit';
    if (isEmpty(district)) errors['district'] = 'Please select district';
    if (isEmpty(county)) errors['county'] = 'Please select county';
    if (isEmpty(subCounty)) errors['subCounty'] = 'Please select sub-county';

    // Required text fields
    if (isEmpty(village)) errors['village'] = 'Village is required';
    if (isEmpty(ward)) errors['ward'] = 'Ward is required';

    // Patient number validation (either IP or OP required)
    if (isEmpty(ipNumber) && isEmpty(opNumber)) {
      errors['patientNumber'] = 'Either IP number or OP number is required';
    }

    return errors;
  }

  /// Check if all validations pass
  static bool isValidPatientData(Map<String, String> errors) {
    return errors.isEmpty;
  }

  // ==========================================================================
  // SANITIZATION METHODS
  // ==========================================================================

  /// Sanitize and format name (trim, proper case)
  static String sanitizeName(String? name) {
    if (isEmpty(name)) return '';
    
    return name!
        .trim()
        .split(' ')
        .map((word) => word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}' : '')
        .where((word) => word.isNotEmpty)
        .join(' ');
  }

  /// Sanitize phone number (remove spaces, format consistently)
  static String sanitizePhoneNumber(String? phone) {
    if (isEmpty(phone)) return '';
    
    final cleaned = phone!.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    return formatPhoneToInternational(cleaned) ?? cleaned;
  }

  /// Sanitize text input (trim, remove extra spaces)
  static String sanitizeText(String? text) {
    if (isEmpty(text)) return '';
    
    return text!
        .trim()
        .replaceAll(RegExp(r'\s+'), ' '); // Replace multiple spaces with single space
  }
}