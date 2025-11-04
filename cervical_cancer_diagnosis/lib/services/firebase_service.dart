import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../constants/app_constants.dart';

/// Core Firebase service providing common database and storage operations
/// Used as base service for all other data services in the app
class FirebaseService {
  // ==========================================================================
  // SINGLETON PATTERN
  // ==========================================================================
  
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // ==========================================================================
  // FIREBASE INSTANCES
  // ==========================================================================
  
  /// Firestore database instance
  late final FirebaseFirestore _firestore;
  
  /// Firebase Storage instance
  late final FirebaseStorage _storage;
  
  /// Initialization flag
  bool _isInitialized = false;

  // ==========================================================================
  // INITIALIZATION
  // ==========================================================================
  
  /// Initialize Firebase services
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _firestore = FirebaseFirestore.instance;
      _storage = FirebaseStorage.instance;
      
      // Configure Firestore settings
      await _configureFirestore();
      
      _isInitialized = true;
      print('FirebaseService initialized successfully');
    } catch (e) {
      print('Error initializing FirebaseService: $e');
      rethrow;
    }
  }

  /// Configure Firestore settings
  Future<void> _configureFirestore() async {
    try {
      // Enable offline persistence for better performance
      if (AppConstants.enableOfflinePersistence) {
        await _firestore.enablePersistence();
      }
      
      // Set timeout settings
      _firestore.settings = const Settings(
        persistenceEnabled: AppConstants.enableOfflinePersistence,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      
      print('Firestore configured successfully');
    } catch (e) {
      print('Error configuring Firestore: $e');
      // Continue anyway - settings configuration is not critical
    }
  }

  // ==========================================================================
  // GETTERS
  // ==========================================================================
  
  /// Get Firestore instance (throws if not initialized)
  FirebaseFirestore get firestore {
    if (!_isInitialized) {
      throw StateError('FirebaseService not initialized. Call initialize() first.');
    }
    return _firestore;
  }
  
  /// Get Storage instance (throws if not initialized)
  FirebaseStorage get storage {
    if (!_isInitialized) {
      throw StateError('FirebaseService not initialized. Call initialize() first.');
    }
    return _storage;
  }

  // ==========================================================================
  // COLLECTION REFERENCES
  // ==========================================================================
  
  /// Get patients collection reference
  CollectionReference get patientsCollection => 
    firestore.collection(AppConstants.patientsCollection);
  
  /// Get specimens collection reference  
  CollectionReference get specimensCollection => 
    firestore.collection(AppConstants.specimensCollection);
    
  /// Get images collection reference
  CollectionReference get imagesCollection => 
    firestore.collection(AppConstants.imagesCollection);
    
  /// Get AI analyses collection reference
  CollectionReference get aiAnalysesCollection => 
    firestore.collection(AppConstants.aiAnalysesCollection);

  // ==========================================================================
  // GENERIC CRUD OPERATIONS
  // ==========================================================================

  /// Create a new document in specified collection
  Future<String> createDocument(String collectionName, Map<String, dynamic> data) async {
    try {
      final docRef = await firestore.collection(collectionName).add(data);
      print('Document created successfully: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating document in $collectionName: $e');
      rethrow;
    }
  }

  /// Create document with custom ID
  Future<void> setDocument(String collectionName, String documentId, Map<String, dynamic> data) async {
    try {
      await firestore.collection(collectionName).doc(documentId).set(data);
      print('Document set successfully: $documentId');
    } catch (e) {
      print('Error setting document $documentId in $collectionName: $e');
      rethrow;
    }
  }

  /// Get document by ID
  Future<DocumentSnapshot?> getDocument(String collectionName, String documentId) async {
    try {
      final doc = await firestore.collection(collectionName).doc(documentId).get();
      return doc.exists ? doc : null;
    } catch (e) {
      print('Error getting document $documentId from $collectionName: $e');
      rethrow;
    }
  }

  /// Update existing document
  Future<void> updateDocument(String collectionName, String documentId, Map<String, dynamic> data) async {
    try {
      await firestore.collection(collectionName).doc(documentId).update(data);
      print('Document updated successfully: $documentId');
    } catch (e) {
      print('Error updating document $documentId in $collectionName: $e');
      rethrow;
    }
  }

  /// Delete document (soft delete by setting isActive: false)
  Future<void> softDeleteDocument(String collectionName, String documentId) async {
    try {
      await updateDocument(collectionName, documentId, {
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('Document soft deleted: $documentId');
    } catch (e) {
      print('Error soft deleting document $documentId: $e');
      rethrow;
    }
  }

  /// Hard delete document (permanent removal)
  Future<void> deleteDocument(String collectionName, String documentId) async {
    try {
      await firestore.collection(collectionName).doc(documentId).delete();
      print('Document deleted permanently: $documentId');
    } catch (e) {
      print('Error deleting document $documentId: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // QUERY OPERATIONS
  // ==========================================================================

  /// Get all documents from collection with optional filters
  Future<QuerySnapshot> getCollection(
    String collectionName, {
    Map<String, dynamic>? whereEquals,
    Map<String, dynamic>? whereIn,
    Map<String, dynamic>? whereGreaterThan,
    Map<String, dynamic>? whereLessThan,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    try {
      Query query = firestore.collection(collectionName);
      
      // Apply filters
      if (whereEquals != null) {
        whereEquals.forEach((field, value) {
          query = query.where(field, isEqualTo: value);
        });
      }
      
      if (whereIn != null) {
        whereIn.forEach((field, values) {
          query = query.where(field, whereIn: values);
        });
      }
      
      if (whereGreaterThan != null) {
        whereGreaterThan.forEach((field, value) {
          query = query.where(field, isGreaterThan: value);
        });
      }
      
      if (whereLessThan != null) {
        whereLessThan.forEach((field, value) {
          query = query.where(field, isLessThan: value);
        });
      }
      
      // Apply ordering
      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }
      
      // Apply limit
      if (limit != null) {
        query = query.limit(limit);
      }
      
      return await query.get();
    } catch (e) {
      print('Error querying collection $collectionName: $e');
      rethrow;
    }
  }

  /// Search documents by text fields
  Future<QuerySnapshot> searchDocuments(
    String collectionName,
    String searchTerm, {
    List<String> searchFields = const ['searchTerms'],
    int? limit,
  }) async {
    try {
      Query query = firestore.collection(collectionName);
      
      // Add array-contains-any search for search terms
      if (searchFields.contains('searchTerms')) {
        final searchWords = searchTerm.toLowerCase().split(' ');
        query = query.where('searchTerms', arrayContainsAny: searchWords);
      }
      
      // Apply limit
      if (limit != null) {
        query = query.limit(limit);
      }
      
      return await query.get();
    } catch (e) {
      print('Error searching documents in $collectionName: $e');
      rethrow;
    }
  }

  /// Get documents with pagination
  Future<QuerySnapshot> getDocumentsPaginated(
    String collectionName, {
    DocumentSnapshot? lastDocument,
    int limit = 20,
    String orderBy = 'createdAt',
    bool descending = true,
    Map<String, dynamic>? whereEquals,
  }) async {
    try {
      Query query = firestore.collection(collectionName);
      
      // Apply filters
      if (whereEquals != null) {
        whereEquals.forEach((field, value) {
          query = query.where(field, isEqualTo: value);
        });
      }
      
      // Order and paginate
      query = query.orderBy(orderBy, descending: descending);
      
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }
      
      return await query.limit(limit).get();
    } catch (e) {
      print('Error getting paginated documents from $collectionName: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // STREAM OPERATIONS
  // ==========================================================================

  /// Get real-time stream of collection
  Stream<QuerySnapshot> getCollectionStream(
    String collectionName, {
    Map<String, dynamic>? whereEquals,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    try {
      Query query = firestore.collection(collectionName);
      
      // Apply filters
      if (whereEquals != null) {
        whereEquals.forEach((field, value) {
          query = query.where(field, isEqualTo: value);
        });
      }
      
      // Apply ordering
      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }
      
      // Apply limit
      if (limit != null) {
        query = query.limit(limit);
      }
      
      return query.snapshots();
    } catch (e) {
      print('Error creating stream for $collectionName: $e');
      rethrow;
    }
  }

  /// Get real-time stream of document
  Stream<DocumentSnapshot> getDocumentStream(String collectionName, String documentId) {
    try {
      return firestore.collection(collectionName).doc(documentId).snapshots();
    } catch (e) {
      print('Error creating document stream for $documentId: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // BATCH OPERATIONS
  // ==========================================================================

  /// Perform batch write operations
  Future<void> batchWrite(List<BatchOperation> operations) async {
    try {
      final batch = firestore.batch();
      
      for (final operation in operations) {
        final docRef = firestore.collection(operation.collectionName).doc(operation.documentId);
        
        switch (operation.type) {
          case BatchOperationType.set:
            batch.set(docRef, operation.data!);
            break;
          case BatchOperationType.update:
            batch.update(docRef, operation.data!);
            break;
          case BatchOperationType.delete:
            batch.delete(docRef);
            break;
        }
      }
      
      await batch.commit();
      print('Batch operation completed successfully with ${operations.length} operations');
    } catch (e) {
      print('Error performing batch operation: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // STORAGE OPERATIONS
  // ==========================================================================

  /// Upload file to Firebase Storage
  Future<String> uploadFile(
    String path,
    List<int> data, {
    Map<String, String>? metadata,
  }) async {
    try {
      final ref = storage.ref().child(path);
      
      // Set metadata if provided
      SettableMetadata? settableMetadata;
      if (metadata != null) {
        settableMetadata = SettableMetadata(
          contentType: metadata['contentType'],
          customMetadata: metadata,
        );
      }
      
      final uploadTask = ref.putData(Uint8List.fromList(data), settableMetadata);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      print('File uploaded successfully: $path');
      return downloadUrl;
    } catch (e) {
      print('Error uploading file to $path: $e');
      rethrow;
    }
  }

  /// Delete file from Firebase Storage
  Future<void> deleteFile(String path) async {
    try {
      await storage.ref().child(path).delete();
      print('File deleted successfully: $path');
    } catch (e) {
      print('Error deleting file $path: $e');
      rethrow;
    }
  }

  /// Get download URL for file
  Future<String> getDownloadUrl(String path) async {
    try {
      return await storage.ref().child(path).getDownloadURL();
    } catch (e) {
      print('Error getting download URL for $path: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // UTILITY METHODS
  // ==========================================================================

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Generate timestamp for createdAt/updatedAt fields
  FieldValue get serverTimestamp => FieldValue.serverTimestamp();

  /// Generate unique ID for documents
  String generateId() => firestore.collection('temp').doc().id;

  /// Test connection to Firebase
  Future<bool> testConnection() async {
    try {
      await firestore.collection('connection_test').limit(1).get();
      return true;
    } catch (e) {
      print('Firebase connection test failed: $e');
      return false;
    }
  }
}

// ==========================================================================
// BATCH OPERATION HELPER CLASSES
// ==========================================================================

/// Represents a batch operation
class BatchOperation {
  final String collectionName;
  final String documentId;
  final BatchOperationType type;
  final Map<String, dynamic>? data;

  BatchOperation({
    required this.collectionName,
    required this.documentId,
    required this.type,
    this.data,
  });

  /// Create set operation
  factory BatchOperation.set(String collectionName, String documentId, Map<String, dynamic> data) {
    return BatchOperation(
      collectionName: collectionName,
      documentId: documentId,
      type: BatchOperationType.set,
      data: data,
    );
  }

  /// Create update operation
  factory BatchOperation.update(String collectionName, String documentId, Map<String, dynamic> data) {
    return BatchOperation(
      collectionName: collectionName,
      documentId: documentId,
      type: BatchOperationType.update,
      data: data,
    );
  }

  /// Create delete operation
  factory BatchOperation.delete(String collectionName, String documentId) {
    return BatchOperation(
      collectionName: collectionName,
      documentId: documentId,
      type: BatchOperationType.delete,
    );
  }
}

/// Types of batch operations
enum BatchOperationType { set, update, delete }