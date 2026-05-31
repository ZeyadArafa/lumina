import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int threshold;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.threshold,
  });
}

const List<Achievement> achievements = [
  Achievement(id: 'first', title: 'Morning Spark', description: 'Read your 1st quote of the day', icon: Icons.wb_sunny, threshold: 1),
  Achievement(id: 'five', title: 'On a Roll', description: 'Read 5 quotes today', icon: Icons.trending_up, threshold: 5),
  Achievement(id: 'ten', title: 'Quote Lover', description: 'Read 10 quotes today', icon: Icons.favorite, threshold: 10),
  Achievement(id: 'twentyfive', title: 'Inspiration Seeker', description: 'Read 25 quotes today', icon: Icons.psychology, threshold: 25),
  Achievement(id: 'fifty', title: 'Wisdom Hunter', description: 'Read 50 quotes today', icon: Icons.auto_stories, threshold: 50),
  Achievement(id: 'hundred', title: 'Legendary', description: 'Read 100 quotes today', icon: Icons.emoji_events, threshold: 100),
];
