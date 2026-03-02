import 'package:flutter/material.dart';
import '../../services/worker_service.dart';
import '../../models/request_model.dart';
import '../../models/worker_model.dart';

class WorkerJobDetailsScreen extends StatefulWidget {
  final ServiceRequest request;
  final Worker worker;

  const WorkerJobDetailsScreen({
    super.key,
    required this.request,
    required this.worker,
  });

  @override
  State<WorkerJobDetailsScreen> createState() => _WorkerJobDetailsScreenState();
}

class _WorkerJobDetailsScreenState extends State<WorkerJobDetailsScreen> {
  final WorkerService _workerService = WorkerService();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    bool isPending = widget.request.status == RequestStatus.pending;
    bool isAccepted = widget.request.status == RequestStatus.accepted;
    bool isInProgress = widget.request.status == RequestStatus.inProgress;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.request.serviceTitle),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Customer Details',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(widget.request.customerName),
                      subtitle: Text(widget.request.customerPhone ?? 'No phone'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on),
                      title: Text(widget.request.customerAddress),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Job Details Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Job Details',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _buildDetailRow('Service', widget.request.serviceTitle),
                    _buildDetailRow('Preferred Time',
                        '${widget.request.preferredTime.day}/${widget.request.preferredTime.month} ${widget.request.preferredTime.hour}:${widget.request.preferredTime.minute}'),
                    _buildDetailRow('Notes', widget.request.notes),
                    _buildDetailRow('Status', widget.request.status.toString().split('.').last),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Action Buttons
            if (isPending)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _acceptJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Accept Job', style: TextStyle(fontSize: 18)),
                ),
              ),

            if (isAccepted) ...[
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _startJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Start Job', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],

            if (isInProgress) ...[
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _completeJob,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Complete Job', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _acceptJob() async {
    setState(() => _isLoading = true);
    try {
      await _workerService.acceptJob(widget.request.id, widget.worker);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job accepted!'), backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _startJob() async {
    setState(() => _isLoading = true);
    try {
      await _workerService.startJob(widget.request.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job started!'), backgroundColor: Colors.orange),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _completeJob() async {
    setState(() => _isLoading = true);
    try {
      await _workerService.completeJob(widget.request.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Job completed!'), backgroundColor: Colors.blue),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}