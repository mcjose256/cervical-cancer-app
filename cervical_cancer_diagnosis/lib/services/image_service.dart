import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/image_model.dart';
import 'firebase_service.dart';

class ImageService {
  static final ImageService _instance = ImageService._internal();
  factory ImageService() => _instance;
  ImageService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  CollectionReference get _collection => _firebaseService.firestore.collection('images');

  /// Upload image to Firebase Storage and save metadata to Firestore
  Future<String> uploadImage({
    required File imageFile,
    required ImageModel imageMetadata,
  }) async {
    try {
      print('=== STARTING IMAGE UPLOAD ===');
      print('File path: ${imageFile.path}');
      print('Specimen ID: ${imageMetadata.specimenId}');
      
      // Step 1: Generate storage path using the model's method
      final storagePath = imageMetadata.generateStoragePath();
      
      print('Storage path: $storagePath');
      
      // Step 2: Upload to Firebase Storage
      final storageRef = _storage.ref().child(storagePath);
      final uploadTask = storageRef.putFile(
        imageFile,
        SettableMetadata(
          contentType: imageMetadata.fileType,
          customMetadata: {
            'patientId': imageMetadata.patientId,
            'specimenId': imageMetadata.specimenId,
            'originalFileName': imageMetadata.originalFileName,
            'qualityScore': imageMetadata.qualityScore.toString(),
            'uploadedBy': imageMetadata.uploadedBy,
          },
        ),
      );

      // Monitor upload progress
      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        final progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
        print('Upload progress: ${progress.toStringAsFixed(2)}%');
      });

      // Wait for upload to complete
      final snapshot = await uploadTask;
      print('✅ Upload complete!');
      
      // Step 3: Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();
      print('Download URL: $downloadUrl');
      
      // Step 4: Update metadata with storage URL
      final updatedMetadata = imageMetadata.copyWith(
        storageUrl: downloadUrl,
        updatedAt: DateTime.now(),
      );
      
      // Step 5: Save metadata to Firestore
      final imageData = updatedMetadata.toMap();
      final docRef = await _collection.add(imageData);
      
      print('✅ Metadata saved to Firestore: ${docRef.id}');
      print('=== UPLOAD COMPLETE ===\n');
      
      return docRef.id;
      
    } catch (e) {
      print('❌ Error uploading image: $e');
      rethrow;
    }
  }

  /// Get all images for a specific specimen
  Future<List<ImageModel>> getImagesBySpecimen(String specimenId) async {
    try {
      final querySnapshot = await _collection
          .where('specimenId', isEqualTo: specimenId)
          .orderBy('captureDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ImageModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('Error getting images for specimen: $e');
      rethrow;
    }
  }

  /// Get real-time stream of images for a specimen
  Stream<List<ImageModel>> getImagesStreamBySpecimen(String specimenId) {
    return _collection
        .where('specimenId', isEqualTo: specimenId)
        .orderBy('captureDate', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ImageModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    });
  }

  /// Get image count for a specimen
  Future<int> getImageCountForSpecimen(String specimenId) async {
    try {
      final querySnapshot = await _collection
          .where('specimenId', isEqualTo: specimenId)
          .get();
      
      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting image count: $e');
      return 0;
    }
  }

  /// Get a single image by ID
  Future<ImageModel?> getImageById(String imageId) async {
    try {
      final doc = await _collection.doc(imageId).get();
      
      if (!doc.exists) return null;
      
      return ImageModel.fromMap(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    } catch (e) {
      print('Error getting image: $e');
      return null;
    }
  }

  /// Update image metadata
  Future<void> updateImage(String imageId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _collection.doc(imageId).update(updates);
      print('✅ Image metadata updated: $imageId');
    } catch (e) {
      print('Error updating image: $e');
      rethrow;
    }
  }

  /// Update image quality score
  Future<void> updateQualityScore(String imageId, int qualityScore) async {
    try {
      await updateImage(imageId, {
        'qualityScore': qualityScore,
      });
    } catch (e) {
      print('Error updating quality score: $e');
      rethrow;
    }
  }

  /// Update processing status
  Future<void> updateProcessingStatus(String imageId, bool isProcessed, bool isAnalyzed) async {
    try {
      await updateImage(imageId, {
        'isProcessed': isProcessed,
        'isAnalyzed': isAnalyzed,
      });
    } catch (e) {
      print('Error updating processing status: $e');
      rethrow;
    }
  }

  /// Delete image (both from Storage and Firestore)
  Future<void> deleteImage(String imageId) async {
    try {
      // Step 1: Get image metadata
      final image = await getImageById(imageId);
      if (image == null) {
        throw Exception('Image not found');
      }

      // Step 2: Delete from Firebase Storage
      try {
        final storageRef = _storage.ref().child(image.generateStoragePath());
        await storageRef.delete();
        print('✅ Deleted from Storage: ${image.generateStoragePath()}');
      } catch (e) {
        print('⚠️ Storage file may not exist: $e');
      }

      // Step 3: Delete from Firestore
      await _collection.doc(imageId).delete();
      print('✅ Deleted from Firestore: $imageId');
      
    } catch (e) {
      print('Error deleting image: $e');
      rethrow;
    }
  }

  /// Get all images for a patient (across all specimens)
  Future<List<ImageModel>> getImagesByPatient(String patientId) async {
    try {
      final querySnapshot = await _collection
          .where('patientId', isEqualTo: patientId)
          .orderBy('captureDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => ImageModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('Error getting images for patient: $e');
      rethrow;
    }
  }

  /// Get images ready for AI analysis
  Future<List<ImageModel>> getAiReadyImages(String specimenId) async {
    try {
      final querySnapshot = await _collection
          .where('specimenId', isEqualTo: specimenId)
          .where('isSuitableForAI', isEqualTo: true)
          .where('isAnalyzed', isEqualTo: false)
          .get();

      return querySnapshot.docs
          .map((doc) => ImageModel.fromMap(
                doc.data() as Map<String, dynamic>,
                doc.id,
              ))
          .toList();
    } catch (e) {
      print('Error getting AI-ready images: $e');
      rethrow;
    }
  }

  /// Batch upload multiple images
  Future<List<String>> uploadMultipleImages({
    required List<File> imageFiles,
    required List<ImageModel> imageMetadataList,
  }) async {
    if (imageFiles.length != imageMetadataList.length) {
      throw Exception('Number of files must match number of metadata entries');
    }

    final imageIds = <String>[];
    
    for (int i = 0; i < imageFiles.length; i++) {
      try {
        final imageId = await uploadImage(
          imageFile: imageFiles[i],
          imageMetadata: imageMetadataList[i],
        );
        imageIds.add(imageId);
        print('✅ Uploaded ${i + 1}/${imageFiles.length}');
      } catch (e) {
        print('❌ Failed to upload image ${i + 1}: $e');
        // Continue with next image
      }
    }
    
    return imageIds;
  }

  /// Get storage statistics for a specimen
  Future<Map<String, dynamic>> getStorageStats(String specimenId) async {
    try {
      final images = await getImagesBySpecimen(specimenId);
      
      int totalSize = 0;
      int totalImages = images.length;
      Map<String, int> formatCounts = {};
      
      for (var image in images) {
        totalSize += image.fileSize;
        formatCounts[image.fileType] = (formatCounts[image.fileType] ?? 0) + 1;
      }
      
      return {
        'totalImages': totalImages,
        'totalSizeBytes': totalSize,
        'totalSizeMB': (totalSize / (1024 * 1024)).toStringAsFixed(2),
        'formatCounts': formatCounts,
        'averageQuality': images.isEmpty 
            ? 0 
            : images.map((e) => e.qualityScore).reduce((a, b) => a + b) / images.length,
      };
    } catch (e) {
      print('Error getting storage stats: $e');
      return {};
    }
  }
}