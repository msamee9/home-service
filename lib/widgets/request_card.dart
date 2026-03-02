import 'package:flutter/material.dart';
import '../models/request_model.dart';

import 'package:flutter/material.dart';
import '../models/request_model.dart';

class RequestCard extends StatelessWidget {
  final ServiceRequest request;
  final VoidCallback onTap;

  const RequestCard({super.key, required this.request, required this.onTap});

  Color _getColor(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending: return Colors.orange;
      case RequestStatus.accepted: return Colors.blue;
      case RequestStatus.inProgress: return Colors.green;
      case RequestStatus.completed: return Colors.grey;
      case RequestStatus.cancelled: return Colors.red;
    }
  }

  String _getText(RequestStatus status) {
    switch (status) {
      case RequestStatus.pending: return 'Pending';
      case RequestStatus.accepted: return 'Accepted';
      case RequestStatus.inProgress: return 'In Progress';
      case RequestStatus.completed: return 'Completed';
      case RequestStatus.cancelled: return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 4)],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: _getColor(request.status).withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.build, color: _getColor(request.status), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(request.serviceTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('${request.requestTime.day}/${request.requestTime.month}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: _getColor(request.status).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(_getText(request.status), style: TextStyle(color: _getColor(request.status), fontSize: 10)),
            ),
          ],
        ),
      ),
    );
  }
}
