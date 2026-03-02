import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/request_model.dart';
import '../models/worker_model.dart';

class WorkerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ============ WORKER PROFILE CREATION ============
  Future<void> createWorkerProfile({
    required String userId,
    required String name,
    required String email,
    required String phone,
    required String profession,
  }) async {
    try {
      await _firestore.collection('workers').doc(userId).set({
        'name': name,
        'email': email,
        'phone': phone,
        'profession': profession,
        'isAvailable': true,
        'rating': 0.0,
        'completedJobs': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to create worker profile: $e');
    }
  }

  // ============ WORKER SIGN IN ============
  Future<Worker?> signInAsWorker(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if user is a worker
      DocumentSnapshot workerDoc = await _firestore
          .collection('workers')
          .doc(result.user!.uid)
          .get();

      if (workerDoc.exists) {
        return Worker.fromFirestore(workerDoc.data() as Map<String, dynamic>, workerDoc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Worker login failed: $e');
    }
  }

  // ============ JOB MANAGEMENT ============

  // Get available jobs (pending requests) - FIXED with correct field names
  Stream<List<ServiceRequest>> getAvailableJobs(String profession) {
    print("🔍 [DEBUG] Worker profession: '$profession'");

    // Also print all pending jobs without filter to see what's in database
    FirebaseFirestore.instance
        .collection('requests')
        .where('status', isEqualTo: 'pending')
        .get()
        .then((snapshot) {
      print("📊 [DEBUG] Total pending jobs in database: ${snapshot.docs.length}");
      snapshot.docs.forEach((doc) {
        Map<String, dynamic> data = doc.data();
        print("   📝 Job: ${data['serviceTitle']} | Category: '${data['category']}'");
      });
    });

    return _firestore
        .collection('requests')
        .where('status', isEqualTo: 'pending')
        .where('category', isEqualTo: profession)
        .snapshots()
        .map((snapshot) {
      print("📊 [DEBUG] Found ${snapshot.docs.length} jobs for profession: '$profession'");

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        return ServiceRequest(
          id: doc.id,
          serviceId: data['serviceId'] ?? '',
          serviceTitle: data['serviceTitle'] ?? 'Unknown Service', // FIXED: Use serviceTitle
          customerId: data['customerId'] ?? '',
          customerName: data['customerName'] ?? 'Customer',
          customerPhone: data['customerPhone'] ?? '',
          customerAddress: data['customerAddress'] ?? '',
          requestTime: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          preferredTime: (data['preferredTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
          notes: data['notes'] ?? '',
          status: RequestStatus.pending,
        );
      }).toList();
    });
  }

  // Get worker's accepted jobs
  Stream<List<ServiceRequest>> getMyJobs(String workerId) {
    return _firestore
        .collection('requests')
        .where('workerId', isEqualTo: workerId)
        .where('status', whereIn: ['accepted', 'inProgress'])
        .orderBy('acceptedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();
        RequestStatus status = RequestStatus.pending;
        switch (data['status']) {
          case 'accepted':
            status = RequestStatus.accepted;
            break;
          case 'inProgress':
            status = RequestStatus.inProgress;
            break;
        }
        return ServiceRequest(
          id: doc.id,
          serviceId: data['serviceId'] ?? '',
          serviceTitle: data['serviceTitle'] ?? 'Unknown Service', // FIXED: Use serviceTitle
          customerId: data['customerId'] ?? '',
          customerName: data['customerName'] ?? 'Customer',
          customerPhone: data['customerPhone'] ?? '',
          customerAddress: data['customerAddress'] ?? '',
          requestTime: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          preferredTime: (data['preferredTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
          notes: data['notes'] ?? '',
          status: status,
          providerId: data['workerId'],
          providerName: data['workerName'],
        );
      }).toList();
    });
  }

  // Accept a job
  Future<void> acceptJob(String requestId, Worker worker) async {
    await _firestore.collection('requests').doc(requestId).update({
      'status': 'accepted',
      'workerId': worker.id,
      'workerName': worker.name,
      'acceptedAt': FieldValue.serverTimestamp(),
    });
  }

  // Start job (in progress)
  Future<void> startJob(String requestId) async {
    await _firestore.collection('requests').doc(requestId).update({
      'status': 'inProgress',
      'startedAt': FieldValue.serverTimestamp(),
    });
  }

  // Complete job
  Future<void> completeJob(String requestId) async {
    await _firestore.collection('requests').doc(requestId).update({
      'status': 'completed',
      'completedAt': FieldValue.serverTimestamp(),
    });

    // Update worker stats
    String? workerId = _auth.currentUser?.uid;
    if (workerId != null) {
      await _firestore.collection('workers').doc(workerId).update({
        'completedJobs': FieldValue.increment(1),
      });
    }
  }

  // Update availability
  Future<void> updateAvailability(bool isAvailable) async {
    String? workerId = _auth.currentUser?.uid;
    if (workerId != null) {
      await _firestore.collection('workers').doc(workerId).update({
        'isAvailable': isAvailable,
      });
    }
  }
}