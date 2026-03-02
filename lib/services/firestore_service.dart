import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/service_model.dart';
import '../models/request_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ============ SERVICES ============

  // Get all services (real-time stream)
  Stream<List<Service>> getServices() {
    return _firestore
        .collection('services')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        // DEBUG: Print actual field names and data
        print("🔍 Document fields: ${doc.data().keys.join(', ')}");
        print("📄 Document data: ${doc.data()}");

        Map<String, dynamic> data = doc.data();

        // Flexible field mapping - tries multiple possible field names
        String title = data['title'] ??
            data['serviceName'] ??
            data['name'] ??
            data['service_title'] ??
            'Unknown Service';

        String description = data['description'] ??
            data['desc'] ??
            data['details'] ??
            '';

        // Handle price (could be string or number)
        String price;
        if (data['price'] is num) {
          price = '\$${data['price']}/hr';
        } else if (data['price'] is String) {
          price = data['price'].toString().startsWith('\$')
              ? data['price']
              : '\$${data['price']}/hr';
        } else {
          price = '\$0/hr';
        }

        // Handle rating (could be string or number)
        String rating;
        if (data['rating'] is num) {
          rating = data['rating'].toString();
        } else if (data['rating'] is String) {
          rating = data['rating'];
        } else {
          rating = '0.0';
        }

        // Handle category
        String category = data['category'] ??
            data['cat'] ??
            data['service_type'] ??
            'General';

        // Handle estimated time
        int estimatedTime = data['estimatedTime'] ??
            data['time'] ??
            data['duration'] ??
            60;

        return Service(
          id: doc.id,
          title: title,
          description: description,
          price: price,
          rating: rating,
          icon: _getIconForCategory(category),
          color: _getColorForCategory(category),
          category: category,
          estimatedTime: estimatedTime,
        );
      }).toList();
    });
  }

  // Get services by category
  Stream<List<Service>> getServicesByCategory(String category) {
    return _firestore
        .collection('services')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();

        String title = data['title'] ??
            data['serviceName'] ??
            data['name'] ??
            'Unknown Service';

        String description = data['description'] ??
            data['desc'] ??
            data['details'] ??
            '';

        String price;
        if (data['price'] is num) {
          price = '\$${data['price']}/hr';
        } else if (data['price'] is String) {
          price = data['price'].toString().startsWith('\$')
              ? data['price']
              : '\$${data['price']}/hr';
        } else {
          price = '\$0/hr';
        }

        String rating = data['rating']?.toString() ?? '0.0';

        return Service(
          id: doc.id,
          title: title,
          description: description,
          price: price,
          rating: rating,
          icon: _getIconForCategory(category),
          color: _getColorForCategory(category),
          category: category,
          estimatedTime: data['estimatedTime'] ?? data['time'] ?? 60,
        );
      }).toList();
    });
  }

  // Helper to get icon based on category
  IconData _getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'plumbing':
        return Icons.plumbing;
      case 'electrical':
        return Icons.electrical_services;
      case 'cleaning':
        return Icons.cleaning_services;
      case 'painting':
        return Icons.format_paint;
      case 'repair':
        return Icons.build;
      default:
        return Icons.build;
    }
  }

  // Helper to get color based on category
  Color _getColorForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'plumbing':
        return Colors.blue;
      case 'electrical':
        return Colors.orange;
      case 'cleaning':
        return Colors.green;
      case 'painting':
        return Colors.purple;
      case 'repair':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // ============ BOOKINGS ============

  // Create a new booking request - FIXED: Now saves category to both fields
  Future<String> createBookingRequest({
    required String serviceId,
    required String serviceTitle,
    required String serviceCategory,
    required String customerAddress,
    required DateTime preferredTime,
    required String notes,
    bool isUrgent = false,
  }) async {
    try {
      String? userId = _auth.currentUser?.uid;
      String? userName = _auth.currentUser?.displayName ?? 'User';
      String? userEmail = _auth.currentUser?.email ?? '';

      if (userId == null) throw Exception('User not logged in');

      DocumentReference docRef = await _firestore.collection('requests').add({
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'serviceCategory': serviceCategory,
        'category': serviceCategory, // ADDED: Save to both fields for compatibility
        'customerId': userId,
        'customerName': userName,
        'customerEmail': userEmail,
        'customerAddress': customerAddress,
        'preferredTime': Timestamp.fromDate(preferredTime),
        'notes': notes,
        'isUrgent': isUrgent,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create booking: $e');
    }
  }

  // Get user's requests
  Stream<List<ServiceRequest>> getUserRequests() {
    String? userId = _auth.currentUser?.uid;

    if (userId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection('requests')
        .where('customerId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data();

        // Parse status
        RequestStatus status = RequestStatus.pending;
        String statusStr = data['status'] ?? 'pending';
        switch (statusStr) {
          case 'accepted':
            status = RequestStatus.accepted;
            break;
          case 'inProgress':
            status = RequestStatus.inProgress;
            break;
          case 'completed':
            status = RequestStatus.completed;
            break;
          case 'cancelled':
            status = RequestStatus.cancelled;
            break;
          default:
            status = RequestStatus.pending;
        }

        return ServiceRequest(
          id: doc.id,
          serviceId: data['serviceId'] ?? '',
          serviceTitle: data['serviceTitle'] ?? '',
          customerId: data['customerId'] ?? '',
          customerName: data['customerName'] ?? '',
          customerPhone: data['customerPhone'] ?? '',
          customerAddress: data['customerAddress'] ?? '',
          requestTime: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          preferredTime: (data['preferredTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
          notes: data['notes'] ?? '',
          status: status,
          providerId: data['workerId'],
          providerName: data['workerName'],
          estimatedCost: data['estimatedCost']?.toDouble(),
        );
      }).toList();
    });
  }

  // Get single request by ID
  Stream<ServiceRequest?> getRequestById(String requestId) {
    return _firestore
        .collection('requests')
        .doc(requestId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;

      Map<String, dynamic> data = doc.data()!;

      RequestStatus status = RequestStatus.pending;
      String statusStr = data['status'] ?? 'pending';
      switch (statusStr) {
        case 'accepted':
          status = RequestStatus.accepted;
          break;
        case 'inProgress':
          status = RequestStatus.inProgress;
          break;
        case 'completed':
          status = RequestStatus.completed;
          break;
        case 'cancelled':
          status = RequestStatus.cancelled;
          break;
        default:
          status = RequestStatus.pending;
      }

      return ServiceRequest(
        id: doc.id,
        serviceId: data['serviceId'] ?? '',
        serviceTitle: data['serviceTitle'] ?? '',
        customerId: data['customerId'] ?? '',
        customerName: data['customerName'] ?? '',
        customerPhone: data['customerPhone'] ?? '',
        customerAddress: data['customerAddress'] ?? '',
        requestTime: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        preferredTime: (data['preferredTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
        notes: data['notes'] ?? '',
        status: status,
        providerId: data['workerId'],
        providerName: data['workerName'],
        estimatedCost: data['estimatedCost']?.toDouble(),
      );
    });
  }

  // Cancel a request
  Future<void> cancelRequest(String requestId) async {
    await _firestore.collection('requests').doc(requestId).update({
      'status': 'cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });
  }
}