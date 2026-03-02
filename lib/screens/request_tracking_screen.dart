import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/request_model.dart';

import '../services/firestore_service.dart'; // Add this import

class RequestTrackingScreen extends StatefulWidget {
  final ServiceRequest request;

  const RequestTrackingScreen({
    super.key,
    required this.request,
  });

  @override
  State<RequestTrackingScreen> createState() => _RequestTrackingScreenState();
}

class _RequestTrackingScreenState extends State<RequestTrackingScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Track ${widget.request.serviceTitle}'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          if (widget.request.status == RequestStatus.pending)
            IconButton(
              icon: const Icon(Icons.cancel),
              onPressed: () => _cancelRequest(context),
            ),
        ],
      ),
      body: StreamBuilder<ServiceRequest?>(
        stream: _firestoreService.getRequestById(widget.request.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          ServiceRequest? request = snapshot.data;
          if (request == null) {
            return const Center(child: Text('Request not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Timeline
                _buildStatusTimeline(request),
                const SizedBox(height: 20),
                // Request Details
                _buildRequestDetails(request),
                const SizedBox(height: 20),
                // Contact Info
                _buildContactInfo(request),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusTimeline(ServiceRequest request) {
    // Your existing timeline code
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request Status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildTimelineItem(
            'Request Submitted',
            request.requestTime,
            isCompleted: true,
            isActive: request.status == RequestStatus.pending,
          ),
          _buildTimelineItem(
            'Request Accepted',
            request.status == RequestStatus.pending
                ? null
                : request.requestTime.add(const Duration(minutes: 30)),
            isCompleted: request.status != RequestStatus.pending,
            isActive: request.status == RequestStatus.accepted,
          ),
          _buildTimelineItem(
            'Service In Progress',
            request.status == RequestStatus.inProgress
                ? DateTime.now()
                : null,
            isCompleted: request.status == RequestStatus.completed ||
                request.status == RequestStatus.inProgress,
            isActive: request.status == RequestStatus.inProgress,
          ),
          _buildTimelineItem(
            'Service Completed',
            request.status == RequestStatus.completed
                ? DateTime.now()
                : null,
            isCompleted: request.status == RequestStatus.completed,
            isActive: false,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestDetails(ServiceRequest request) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Request Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow('Service', request.serviceTitle),
          _buildDetailRow('Address', request.customerAddress),
          _buildDetailRow('Preferred Time', _formatDateTime(request.preferredTime)),
          _buildDetailRow('Notes', request.notes),
        ],
      ),
    );
  }

  Widget _buildContactInfo(ServiceRequest request) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contact Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: Colors.blue),
            ),
            title: Text(request.customerName),
            subtitle: const Text('Customer'),
          ),
          if (request.providerName != null) ...[
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.handyman, color: Colors.green),
              ),
              title: Text(request.providerName!),
              subtitle: const Text('Service Provider'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
      String title,
      DateTime? time, {
        required bool isCompleted,
        required bool isActive,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? Colors.green
                      : isActive
                      ? Colors.blue
                      : Colors.grey[300],
                ),
              ),
              if (title != 'Service Completed')
                Container(
                  width: 2,
                  height: 40,
                  color: isCompleted ? Colors.green : Colors.grey[300],
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted
                        ? Colors.green
                        : isActive
                        ? Colors.blue
                        : Colors.grey,
                  ),
                ),
                if (time != null)
                  Text(
                    _formatDateTime(time),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _cancelRequest(BuildContext context) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request'),
        content: const Text('Are you sure you want to cancel this request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _firestoreService.cancelRequest(widget.request.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Request cancelled'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
