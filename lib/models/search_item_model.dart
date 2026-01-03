import 'package:flutter/material.dart';

class SearchItemModel {
  final String name;
  final IconData icon;
  final Color color;
  final String route;

  SearchItemModel({
    required this.name,
    required this.icon,
    required this.color,
    required this.route,
  });
}