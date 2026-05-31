import 'package:flutter/material.dart';

class Quote {
  final String text;
  final String author;
  final IconData icon;
  final String category;

  const Quote({
    required this.text,
    required this.author,
    required this.icon,
    required this.category,
  });
}
