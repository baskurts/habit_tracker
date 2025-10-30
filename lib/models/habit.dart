import 'package:flutter/material.dart';

enum HabitType { build, quit }
enum GoalPeriod { day, week, month }

class Habit {
  final String id;
  final String name;
  final String? description;
  final HabitType type;
  final Color color;
  final DateTime date;
  final GoalPeriod goalPeriod;
  bool isCompleted;

  Habit({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.color,
    required this.date,
    this.goalPeriod = GoalPeriod.day,
    this.isCompleted = false,
  });

  // Convert to Map for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.index,
      'color': color.value,
      'date': date.toIso8601String(),
      'goalPeriod': goalPeriod.index,
      'isCompleted': isCompleted,
    };
  }

  // Create from Map
  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      type: HabitType.values[json['type'] as int],
      color: Color(json['color'] as int),
      date: DateTime.parse(json['date'] as String),
      goalPeriod: json['goalPeriod'] != null
          ? GoalPeriod.values[json['goalPeriod'] as int]
          : GoalPeriod.day,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }

  // Copy with method for updates
  Habit copyWith({
    String? id,
    String? name,
    String? description,
    HabitType? type,
    Color? color,
    DateTime? date,
    GoalPeriod? goalPeriod,
    bool? isCompleted,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      color: color ?? this.color,
      date: date ?? this.date,
      goalPeriod: goalPeriod ?? this.goalPeriod,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  // Get a unique key for storage based on date
  String get dateKey => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}