import 'package:flutter/material.dart';

class NavItem {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isSelected;

  NavItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.isSelected = false,
  });
}
