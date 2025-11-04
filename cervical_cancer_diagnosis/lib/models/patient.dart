// lib/models/patient.dart
// Patient data model with Firestore integration and validation

import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_constants.dart';
import '../utils/validators.dart';
import '../utils/date_helper.dart';

class Patient {
  final String? id;
  final String firstName;
  final String surname;
  final int age;
  final DateTime dateOfBirth;
  final String sex;
  final String village;
  final String contactNumber;
  final String nextOfKinName;
  final String nextOfKinRelationship;
  final String nextOfKinContactNumber;
  final String tribe;
  final String race;
  final String hospital;
  final String unit;
  final String ward;
  final String? ipNumber;
  final String? opNumber;
  final String subCounty;
  final String county;
  final String district;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  Patient({
    this.id,
    required this.firstName,
    required this.surname,
    required this.age,
    required this.dateOfBirth,
    required this.sex,
    required this.village,
    required this.contactNumber,
    required this.nextOfKinName,
    required this.nextOfKinRelationship,
    required this.nextOfKinContactNumber,
    required this.tribe,
    required this.race,
    required this.hospital,
    required this.unit,
    required this.ward,
    this.ipNumber,
    this.opNumber,
    required this.subCounty,
    required this.county,
    required this.district,
    required this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  // ==========================================================================
  // COMPUTED PROPERTIES
  // ==========================================================================

  String get fullName => '$firstName $surname';
  String get initials => '${firstName[0]}${surname[0]}';

  String get patientType {
    if (ipNumber != null && ipNumber!.isNotEmpty) return 'Inpatient';
    if (opNumber != null && opNumber!.isNotEmpty) return 'Outpatient';
    return 'Unknown';
  }

  String? get patientIdentifier => ipNumber ?? opNumber;
  int get calculatedAge => DateHelper.calculateAge(dateOfBirth);
  bool get ageIsConsistent => age == calculatedAge;
  String get displayName => '$fullName ($age yrs)';

  String get formattedContact {
    if (AppConstants.isValidUgandaPhoneNumber(contactNumber)) {
      return contactNumber;
    }
    return contactNumber;
  }

  String get nextOfKinSummary => '$nextOfKinName ($nextOfKinRelationship)';

  // ==========================================================================
  // VALIDATION METHODS
  // ==========================================================================

  Map<String, String?> validate() {
    final errors = <String, String?>{};

    if (!Validators.isValidName(firstName)) {
      errors['firstName'] = 'First name must be at least ${AppConstants.minNameLength} characters';
    }
    if (!Validators.isValidName(surname)) {
      errors['surname'] = 'Surname must be at least ${AppConstants.minNameLength} characters';
    }

    if (!Validators.isValidAge(age)) {
      errors['age'] = 'Age must be between ${AppConstants.minPatientAge} and ${AppConstants.maxPatientAge}';
    }

    final today = DateTime.now();
    if (dateOfBirth.isAfter(today)) {
      errors['dateOfBirth'] = 'Date of birth cannot be in the future';
    }

    if (!ageIsConsistent) {
      errors['age'] = 'Age does not match date of birth. Calculated age: $calculatedAge';
    }

    if (!Validators.isValidUgandanPhoneNumber(contactNumber)) {
      errors['contactNumber'] = 'Invalid Uganda phone number format. Use +256XXXXXXXXX';
    }

    if (!Validators.isValidUgandanPhoneNumber(nextOfKinContactNumber)) {
      errors['nextOfKinContactNumber'] = 'Invalid next of kin phone number format';
    }

    if (!Validators.isNotEmpty(village)) {
      errors['village'] = 'Village is required';
    }
    if (!Validators.isNotEmpty(nextOfKinName)) {
      errors['nextOfKinName'] = 'Next of kin name is required';
    }
    if (!Validators.isNotEmpty(hospital)) {
      errors['hospital'] = 'Hospital is required';
    }
    if (!Validators.isNotEmpty(unit)) {
      errors['unit'] = 'Hospital unit is required';
    }
    if (!Validators.isNotEmpty(ward)) {
      errors['ward'] = 'Ward is required';
    }

    if ((ipNumber == null || ipNumber!.isEmpty) && 
        (opNumber == null || opNumber!.isEmpty)) {
      errors['patientNumber'] = 'Either IP number or OP number is required';
    }

    return errors;
  }

  bool get isValid => validate().isEmpty;

  String? get validationSummary {
    final errors = validate();
    if (errors.isEmpty) return null;
    
    return errors.values
        .where((error) => error != null)
        .join(', ');
  }

  // ==========================================================================
  // FIRESTORE SERIALIZATION
  // ==========================================================================

  Map<String, dynamic> toMap() {
    return {
      'firstName': firstName,
      'surname': surname,
      'age': age,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'sex': sex,
      'village': village,
      'contactNumber': contactNumber,
      'nextOfKinName': nextOfKinName,
      'nextOfKinRelationship': nextOfKinRelationship,
      'nextOfKinContactNumber': nextOfKinContactNumber,
      'tribe': tribe,
      'race': race,
      'hospital': hospital,
      'unit': unit,
      'ward': ward,
      'ipNumber': ipNumber,
      'opNumber': opNumber,
      'subCounty': subCounty,
      'county': county,
      'district': district,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'isActive': isActive,
      
      // Additional metadata
      'patientType': patientType,
      'fullName': fullName,
      'calculatedAge': calculatedAge,
      'searchTerms': _generateSearchTerms(),
    };
  }

  factory Patient.fromMap(Map<String, dynamic> map, String documentId) {
    return Patient(
      id: documentId,
      firstName: map['firstName']?.toString() ?? '',
      surname: map['surname']?.toString() ?? '',
      age: _parseAge(map['age']),
      dateOfBirth: _parseTimestamp(map['dateOfBirth']),
      sex: map['sex']?.toString() ?? '',
      village: map['village']?.toString() ?? '',
      contactNumber: map['contactNumber']?.toString() ?? '',
      nextOfKinName: map['nextOfKinName']?.toString() ?? '',
      nextOfKinRelationship: map['nextOfKinRelationship']?.toString() ?? '',
      nextOfKinContactNumber: map['nextOfKinContactNumber']?.toString() ?? '',
      tribe: map['tribe']?.toString() ?? '',
      race: map['race']?.toString() ?? '',
      hospital: map['hospital']?.toString() ?? '',
      unit: map['unit']?.toString() ?? '',
      ward: map['ward']?.toString() ?? '',
      ipNumber: map['ipNumber']?.toString(),
      opNumber: map['opNumber']?.toString(),
      subCounty: map['subCounty']?.toString() ?? '',
      county: map['county']?.toString() ?? '',
      district: map['district']?.toString() ?? '',
      createdAt: _parseTimestamp(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? _parseTimestamp(map['updatedAt']) : null,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  factory Patient.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return Patient.fromMap(data, snapshot.id);
  }

  // ==========================================================================
  // UTILITY METHODS
  // ==========================================================================

  static int _parseAge(dynamic age) {
    if (age is int) return age;
    if (age is String) return int.tryParse(age) ?? 0;
    if (age is double) return age.round();
    return 0;
  }

  static DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) return timestamp.toDate();
    if (timestamp is String) return DateTime.tryParse(timestamp) ?? DateTime.now();
    return DateTime.now();
  }

  List<String> _generateSearchTerms() {
    final terms = <String>[];
    
    terms.add(firstName.toLowerCase());
    terms.add(surname.toLowerCase());
    terms.add(fullName.toLowerCase());
    terms.add(contactNumber);
    if (ipNumber != null) terms.add(ipNumber!);
    if (opNumber != null) terms.add(opNumber!);
    terms.add(village.toLowerCase());
    terms.add(district.toLowerCase());
    terms.add(hospital.toLowerCase());
    
    return terms.where((term) => term.isNotEmpty).toSet().toList();
  }

  // ==========================================================================
  // COPY AND UPDATE METHODS
  // ==========================================================================

  Patient copyWith({
    String? id,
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
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return Patient(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      surname: surname ?? this.surname,
      age: age ?? this.age,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      sex: sex ?? this.sex,
      village: village ?? this.village,
      contactNumber: contactNumber ?? this.contactNumber,
      nextOfKinName: nextOfKinName ?? this.nextOfKinName,
      nextOfKinRelationship: nextOfKinRelationship ?? this.nextOfKinRelationship,
      nextOfKinContactNumber: nextOfKinContactNumber ?? this.nextOfKinContactNumber,
      tribe: tribe ?? this.tribe,
      race: race ?? this.race,
      hospital: hospital ?? this.hospital,
      unit: unit ?? this.unit,
      ward: ward ?? this.ward,
      ipNumber: ipNumber ?? this.ipNumber,
      opNumber: opNumber ?? this.opNumber,
      subCounty: subCounty ?? this.subCounty,
      county: county ?? this.county,
      district: district ?? this.district,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isActive: isActive ?? this.isActive,
    );
  }

  Patient withUpdatedTimestamp() {
    return copyWith(updatedAt: DateTime.now());
  }

  // ==========================================================================
  // COMPARISON AND EQUALITY
  // ==========================================================================

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Patient &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          firstName == other.firstName &&
          surname == other.surname &&
          contactNumber == other.contactNumber;

  @override
  int get hashCode =>
      id.hashCode ^
      firstName.hashCode ^
      surname.hashCode ^
      contactNumber.hashCode;

  @override
  String toString() {
    return 'Patient(id: $id, name: $fullName, age: $age, hospital: $hospital, type: $patientType)';
  }

  // ==========================================================================
  // FACTORY CONSTRUCTORS
  // ==========================================================================

  factory Patient.test({
    String? id,
    String firstName = 'Test',
    String surname = 'Patient',
    int age = 35,
    String sex = 'female',
    String district = 'Mbarara',
  }) {
    final now = DateTime.now();
    final dateOfBirth = DateTime(now.year - age, now.month, now.day);

    return Patient(
      id: id,
      firstName: firstName,
      surname: surname,
      age: age,
      dateOfBirth: dateOfBirth,
      sex: sex,
      village: 'Test Village',
      contactNumber: '+256701234567',
      nextOfKinName: 'Test Next of Kin',
      nextOfKinRelationship: 'spouse',
      nextOfKinContactNumber: '+256701234568',
      tribe: 'Banyankole',
      race: 'African',
      hospital: 'Mbarara Regional Referral Hospital',
      unit: 'Gynecology',
      ward: 'Ward 3A',
      ipNumber: 'IP123456',
      subCounty: 'Kakoba',
      county: 'Kashari',
      district: district,
      createdAt: now,
      isActive: true,
    );
  }

  factory Patient.empty() {
    final now = DateTime.now();
    
    return Patient(
      firstName: '',
      surname: '',
      age: 0,
      dateOfBirth: now,
      sex: '',
      village: '',
      contactNumber: '',
      nextOfKinName: '',
      nextOfKinRelationship: '',
      nextOfKinContactNumber: '',
      tribe: '',
      race: '',
      hospital: '',
      unit: '',
      ward: '',
      subCounty: '',
      county: '',
      district: '',
      createdAt: now,
      isActive: true,
    );
  }
}