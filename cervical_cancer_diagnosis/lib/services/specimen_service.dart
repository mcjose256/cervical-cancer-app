import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/specimen.dart';
import 'firebase_service.dart';

class SpecimenService {
  static final SpecimenService _instance = SpecimenService._internal();
  factory SpecimenService() => _instance;
  SpecimenService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  
  CollectionReference get collection => _firebaseService.firestore.collection('specimens');

  // CREATE
  Future<String> createSpecimen(Specimen specimen) async {
    try {
      final specimenData = specimen.copyWith(
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      print('=== SAVING SPECIMEN ===');
      print('Specimen Number: ${specimenData.specimenNumber}');
      print('Patient ID: ${specimenData.patientId}');
      print('Type: ${specimenData.specimenType}');

      final docRef = await collection.add(specimenData.toMap());
      print('✅ Specimen created successfully: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating specimen: $e');
      rethrow;
    }
  }

  // READ
  Future<Specimen?> getSpecimenById(String specimenId) async {
    try {
      final doc = await collection.doc(specimenId).get();
      if (!doc.exists) return null;
      return Specimen.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    } catch (e) {
      print('Error getting specimen: $e');
      rethrow;
    }
  }

  // GET SPECIMENS BY PATIENT
  Future<List<Specimen>> getSpecimensByPatient(String patientId) async {
    try {
      final querySnapshot = await collection
          .where('patientId', isEqualTo: patientId)
          .orderBy('collectionDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Specimen.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Error getting specimens for patient: $e');
      rethrow;
    }
  }

  // STREAM SPECIMENS BY PATIENT
  Stream<List<Specimen>> getSpecimensStreamByPatient(String patientId) {
    return collection
        .where('patientId', isEqualTo: patientId)
        .orderBy('collectionDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Specimen.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  // UPDATE
  Future<void> updateSpecimen(String specimenId, Specimen specimen) async {
    try {
      final specimenData = specimen.copyWith(updatedAt: DateTime.now());
      await collection.doc(specimenId).update(specimenData.toMap());
      print('✅ Specimen updated successfully: $specimenId');
    } catch (e) {
      print('❌ Error updating specimen: $e');
      rethrow;
    }
  }

  // UPDATE STATUS
  Future<void> updateSpecimenStatus(String specimenId, String newStatus) async {
    try {
      await collection.doc(specimenId).update({
        'status': newStatus,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
      print('✅ Specimen status updated: $specimenId -> $newStatus');
    } catch (e) {
      print('❌ Error updating specimen status: $e');
      rethrow;
    }
  }
}