import 'package:flutter/material.dart';

class QuoteCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const QuoteCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });
}

const List<QuoteCategory> categories = [
  QuoteCategory(id: 'all', name: 'All', icon: Icons.explore, color: Colors.indigo),
  QuoteCategory(id: 'success', name: 'Success', icon: Icons.emoji_events, color: Colors.amber),
  QuoteCategory(id: 'wisdom', name: 'Wisdom', icon: Icons.auto_stories, color: Colors.indigo),
  QuoteCategory(id: 'perseverance', name: 'Perseverance', icon: Icons.trending_up, color: Colors.green),
  QuoteCategory(id: 'happiness', name: 'Happiness', icon: Icons.mood, color: Colors.pink),
  QuoteCategory(id: 'creativity', name: 'Creativity', icon: Icons.palette, color: Colors.purple),
  QuoteCategory(id: 'life', name: 'Life', icon: Icons.public, color: Colors.blue),
  QuoteCategory(id: 'courage', name: 'Courage', icon: Icons.bolt, color: Colors.orange),
];

QuoteCategory categoryById(String id) =>
    categories.firstWhere((c) => c.id == id);
