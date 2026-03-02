import 'package:flutter/material.dart';
import '../models/service_model.dart';

class AppConstants {
  static final List<Map<String, dynamic>> categories = [
    {'title': 'Plumbing', 'icon': Icons.plumbing, 'color': Colors.blue},
    {'title': 'Electrical', 'icon': Icons.electrical_services, 'color': Colors.orange},
    {'title': 'Cleaning', 'icon': Icons.cleaning_services, 'color': Colors.green},
    {'title': 'Painting', 'icon': Icons.format_paint, 'color': Colors.purple},
    {'title': 'Repair', 'icon': Icons.build, 'color': Colors.red},
  ];

  static final List<Service> services = [
    Service(
      id: '1',
      title: 'Plumbing Repair',
      description: 'Fix leaks, unclog drains, install fixtures',
      price: '\$50/hr',
      rating: '4.8',
      icon: Icons.plumbing,
      color: Colors.blue,
      category: 'Plumbing',
      estimatedTime: 60,
    ),
    Service(
      id: '2',
      title: 'Electrical Work',
      description: 'Wiring, fixture installation, repairs',
      price: '\$60/hr',
      rating: '4.7',
      icon: Icons.electrical_services,
      color: Colors.orange,
      category: 'Electrical',
      estimatedTime: 45,
    ),
  ];
}