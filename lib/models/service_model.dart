import 'package:flutter/material.dart';

class Service {
  final String id;
  final String title;
  final String description;
  final String price;
  final String rating;
  final IconData icon;
  final Color color;
  final String category;
  final int estimatedTime;

  Service({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.rating,
    required this.icon,
    required this.color,
    required this.category,
    required this.estimatedTime,
  });
}