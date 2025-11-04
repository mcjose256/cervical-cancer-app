import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient.dart';
import 'firebase_service.dart';

/// Service for managing patient data and operations
class PatientService {
  static final PatientService _instance = PatientService._internal();
  factory PatientService() => _instance;
  PatientService._internal();

  final FirebaseService _firebaseService = FirebaseService();
 
 // CollectionReference get _collection => _firebaseService.patientsCollection;
  CollectionReference get collection => _firebaseService.patientsCollection;

  // CREATE
  Future<String> createPatient(Patient patient) async {
    try {
      // VALIDATION TEMPORARILY DISABLED - Re-enable after fixing phone format
      // final validationErrors = patient.validate();
      // if (validationErrors.isNotEmpty) {
      //   throw Exception('Validation failed: ${validationErrors.values.first}');
      // }

      final patientData = patient.copyWith(
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: true,
      );

      print('=== SAVING PATIENT ===');
      print('Name: ${patientData.fullName}');
      print('Age: ${patientData.age}');
      print('District: ${patientData.district}');
      print('isActive: ${patientData.isActive}');

      final docRef = await collection.add(patientData.toMap());
      print('✅ Patient created successfully: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating patient: $e');
      rethrow;
    }
  }

  // READ
  Future<Patient?> getPatientById(String patientId) async {
    try {
      final doc = await collection.doc(patientId).get();
      if (!doc.exists) return null;
      return Patient.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      print('Error getting patient: $e');
      rethrow;
    }
  }

  Future<List<Patient>> getAllPatients() async {
    try {
      final querySnapshot = await collection
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
     
      return querySnapshot.docs
          .map((doc) => Patient.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error getting patients: $e');
      rethrow;
    }
  }

  // STREAM
  Stream<List<Patient>> getPatientsStream() {
    return collection
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Patient.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // STATISTICS
  Future<Map<String, dynamic>> getPatientStatistics() async {
    try {
      final allPatients = await getAllPatients();

      if (allPatients.isEmpty) {
        return {
          'totalPatients': 0,
          'femaleCount': 0,
          'maleCount': 0,
          'averageAge': 0.0,
          'ageGroups': <String, int>{},
          'locationDistribution': <String, int>{},
          'recentRegistrations': <Patient>[],
          'lastUpdated': DateTime.now(),
        };
      }

      final stats = {
        'totalPatients': allPatients.length,
        'femaleCount': allPatients.where((p) => p.sex.toLowerCase() == 'female').length,
        'maleCount': allPatients.where((p) => p.sex.toLowerCase() == 'male').length,
        'averageAge': allPatients.map((p) => p.age).reduce((a, b) => a + b) / allPatients.length,
        'ageGroups': _calculateAgeGroups(allPatients),
        'locationDistribution': _calculateLocationDistribution(allPatients),
        'recentRegistrations': await getRecentPatients(limit: 10),
        'lastUpdated': DateTime.now(),
      };

      return stats;
    } catch (e) {
      print('Error getting patient statistics: $e');
      rethrow;
    }
  }

  Map<String, int> _calculateAgeGroups(List<Patient> patients) {
    final ageGroups = <String, int>{
      '0-17': 0,
      '18-30': 0,
      '31-50': 0,
      '51-65': 0,
      '65+': 0,
    };

    for (final patient in patients) {
      if (patient.age < 18) {
        ageGroups['0-17'] = (ageGroups['0-17'] ?? 0) + 1;
      } else if (patient.age <= 30) {
        ageGroups['18-30'] = (ageGroups['18-30'] ?? 0) + 1;
      } else if (patient.age <= 50) {
        ageGroups['31-50'] = (ageGroups['31-50'] ?? 0) + 1;
      } else if (patient.age <= 65) {
        ageGroups['51-65'] = (ageGroups['51-65'] ?? 0) + 1;
      } else {
        ageGroups['65+'] = (ageGroups['65+'] ?? 0) + 1;
      }
    }

    return ageGroups;
  }

  Map<String, int> _calculateLocationDistribution(List<Patient> patients) {
    final distribution = <String, int>{};

    for (final patient in patients) {
      final district = patient.district;
      distribution[district] = (distribution[district] ?? 0) + 1;
    }

    return distribution;
  }

  Future<List<Patient>> getRecentPatients({int limit = 10}) async {
    try {
      final querySnapshot = await collection
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => Patient.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error getting recent patients: $e');
      return [];
    }
  }
}