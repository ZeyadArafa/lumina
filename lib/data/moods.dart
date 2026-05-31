import 'package:flutter/material.dart';

class Mood {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<String> categories;

  const Mood({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.categories,
  });
}

const List<Mood> moods = [
  Mood(id: 'all', name: 'All', icon: Icons.explore, color: Colors.grey, categories: []),
  Mood(id: 'happy', name: 'Happy', icon: Icons.sentiment_satisfied, color: Colors.amber, categories: ['happiness']),
  Mood(id: 'motivated', name: 'Motivated', icon: Icons.local_fire_department, color: Colors.deepOrange, categories: ['success', 'perseverance']),
  Mood(id: 'calm', name: 'Calm', icon: Icons.self_improvement, color: Colors.teal, categories: ['wisdom', 'life']),
  Mood(id: 'reflective', name: 'Reflective', icon: Icons.nightlight, color: Colors.indigo, categories: ['life', 'wisdom']),
  Mood(id: 'brave', name: 'Brave', icon: Icons.shield, color: Colors.red, categories: ['courage', 'creativity']),
];
