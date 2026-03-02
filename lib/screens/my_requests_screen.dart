import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/request_card.dart';
import '../models/request_model.dart';
import 'request_tracking_screen.dart';

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Requests'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Pending'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: StreamBuilder<List<ServiceRequest>>(
        stream: _firestoreService.getUserRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<ServiceRequest> allRequests = snapshot.data ?? [];

          List<ServiceRequest> activeRequests = allRequests
              .where((r) => r.status == RequestStatus.accepted || r.status == RequestStatus.inProgress)
              .toList();

          List<ServiceRequest> pendingRequests = allRequests
              .where((r) => r.status == RequestStatus.pending)
              .toList();

          List<ServiceRequest> completedRequests = allRequests
              .where((r) => r.status == RequestStatus.completed)
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildRequestList(activeRequests, 'No active requests'),
              _buildRequestList(pendingRequests, 'No pending requests'),
              _buildRequestList(completedRequests, 'No completed requests'),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRequestList(List<ServiceRequest> requests, String emptyMessage) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(emptyMessage, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return RequestCard(
          request: request,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RequestTrackingScreen(request: request),
              ),
            );
          },
        );
      },
    );
  }
}