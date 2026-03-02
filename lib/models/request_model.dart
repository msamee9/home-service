enum RequestStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled
}

class ServiceRequest {
  final String id;
  final String serviceId;
  final String serviceTitle;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final DateTime requestTime;
  final DateTime preferredTime;
  final String notes;
  RequestStatus status;
  String? providerId;
  String? providerName;
  double? estimatedCost;

  ServiceRequest({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.requestTime,
    required this.preferredTime,
    required this.notes,
    this.status = RequestStatus.pending,
    this.providerId,
    this.providerName,
    this.estimatedCost,
  });
}