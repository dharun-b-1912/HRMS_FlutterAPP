import 'package:flutter/material.dart';
import 'employee_request_model.dart';

class RequestCategoryModel {
  final RequestType type;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final bool isAvailable;

  const RequestCategoryModel({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    this.isAvailable = true,
  });
}
