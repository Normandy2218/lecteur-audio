import 'package:flutter/material.dart';

/// A browsable music category shown on the Explore screen.
class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Built-in categories used on the Explore screen.
class PredefinedCategories {
  PredefinedCategories._();

  static const List<Category> all = [
    Category(
      id: 'pop',
      name: 'Pop',
      icon: Icons.music_note_rounded,
      color: Color(0xFFE040FB),
    ),
    Category(
      id: 'chill',
      name: 'Chill',
      icon: Icons.spa_rounded,
      color: Color(0xFF40C4FF),
    ),
    Category(
      id: 'workout',
      name: 'Workout',
      icon: Icons.fitness_center_rounded,
      color: Color(0xFFFF5252),
    ),
    Category(
      id: 'party',
      name: 'Party',
      icon: Icons.celebration_rounded,
      color: Color(0xFFFFD740),
    ),
    Category(
      id: 'focus',
      name: 'Focus',
      icon: Icons.psychology_rounded,
      color: Color(0xFF69F0AE),
    ),
    Category(
      id: 'jazz',
      name: 'Jazz',
      icon: Icons.piano_rounded,
      color: Color(0xFFFFAB40),
    ),
    Category(
      id: 'rock',
      name: 'Rock',
      icon: Icons.electric_bolt_rounded,
      color: Color(0xFFFF6E40),
    ),
    Category(
      id: 'classical',
      name: 'Classical',
      icon: Icons.library_music_rounded,
      color: Color(0xFF7C4DFF),
    ),
  ];
}
