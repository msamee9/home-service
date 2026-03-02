class Worker {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String profession;
  final bool isAvailable;
  final double rating;
  final int completedJobs;

  Worker({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.profession,
    required this.isAvailable,
    required this.rating,
    required this.completedJobs,
  });

  factory Worker.fromFirestore(Map<String, dynamic> data, String id) {
    return Worker(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      profession: data['profession'] ?? '',
      isAvailable: data['isAvailable'] ?? true,
      rating: (data['rating'] ?? 0).toDouble(),
      completedJobs: data['completedJobs'] ?? 0,
    );
  }
}