import 'package:flutter/material.dart';

class TypeColors {
  static const Map<String, Color> _map = {
    'fire': Color(0xFFFF6B35),
    'water': Color(0xFF4A90D9),
    'grass': Color(0xFF48B830),
    'electric': Color(0xFFF7D02C),
    'ice': Color(0xFF98D8D8),
    'fighting': Color(0xFFC22E28),
    'poison': Color(0xFFA33EA1),
    'ground': Color(0xFFE2BF65),
    'flying': Color(0xFFA98FF3),
    'psychic': Color(0xFFF95587),
    'bug': Color(0xFFA6B91A),
    'rock': Color(0xFFB6A136),
    'ghost': Color(0xFF735797),
    'dragon': Color(0xFF6F35FC),
    'dark': Color(0xFF705746),
    'steel': Color(0xFFB7B7CE),
    'fairy': Color(0xFFD685AD),
    'normal': Color(0xFF9199A1),
  };

  static Color fromName(String type) => _map[type.toLowerCase()] ?? _map['normal']!;

  static List<Color> gradientFromType(String type) {
    final base = fromName(type);
    return [base, base.withOpacity(0.5)];
  }
}
