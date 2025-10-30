import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

class StorageService {
  static final StorageService instance = StorageService._();
  StorageService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Get habits for a specific date
  List<Habit> getHabitsForDate(DateTime date) {
    final dateKey = _getDateKey(date);
    final habitsJson = _prefs.getString('habits_$dateKey');

    if (habitsJson == null) return [];

    final List<dynamic> habitsList = json.decode(habitsJson);
    return habitsList.map((h) => Habit.fromJson(h as Map<String, dynamic>)).toList();
  }

  // Save habits for a specific date
  Future<void> saveHabitsForDate(DateTime date, List<Habit> habits) async {
    final dateKey = _getDateKey(date);
    final habitsJson = json.encode(habits.map((h) => h.toJson()).toList());
    await _prefs.setString('habits_$dateKey', habitsJson);
  }

  // Add a single habit
  Future<void> addHabit(Habit habit) async {
    final habits = getHabitsForDate(habit.date);
    habits.add(habit);
    await saveHabitsForDate(habit.date, habits);
  }

  // Update a habit's completion status
  Future<void> updateHabitCompletion(DateTime date, String habitId, bool isCompleted) async {
    final habits = getHabitsForDate(date);
    final index = habits.indexWhere((h) => h.id == habitId);

    if (index != -1) {
      habits[index] = habits[index].copyWith(isCompleted: isCompleted);
      await saveHabitsForDate(date, habits);
    }
  }

  // Delete a habit for a specific date
  Future<void> deleteHabitForDate(DateTime date, String habitId) async {
    final habits = getHabitsForDate(date);
    habits.removeWhere((h) => h.id == habitId);
    await saveHabitsForDate(date, habits);
  }

  // Delete all habits with a specific name across all dates
  Future<void> deleteHabitEverywhere(String habitName) async {
    // Get all stored keys
    final keys = _prefs.getKeys();
    final habitKeys = keys.where((key) => key.startsWith('habits_')).toList();

    for (final key in habitKeys) {
      final habitsJson = _prefs.getString(key);
      if (habitsJson != null) {
        final List<dynamic> habitsList = json.decode(habitsJson);
        final habits = habitsList
            .map((h) => Habit.fromJson(h as Map<String, dynamic>))
            .where((h) => h.name != habitName)
            .toList();

        if (habits.length != habitsList.length) {
          // Some habits were removed, save the updated list
          final updatedJson = json.encode(habits.map((h) => h.toJson()).toList());
          await _prefs.setString(key, updatedJson);
        }
      }
    }
  }

  // Get habits for a date range (for weekly/monthly views)
  List<Habit> getHabitsForDateRange(DateTime start, DateTime end) {
    final habits = <Habit>[];

    for (DateTime date = start;
    date.isBefore(end.add(const Duration(days: 1)));
    date = date.add(const Duration(days: 1))) {
      habits.addAll(getHabitsForDate(date));
    }

    return habits;
  }

  // Get unique habit names from a date range
  Set<String> getUniqueHabitNames(DateTime start, DateTime end) {
    final habits = getHabitsForDateRange(start, end);
    return habits.map((h) => h.name).toSet();
  }

  // Get habit progress for a specific habit name in a date range
  Map<DateTime, bool> getHabitProgress(String habitName, DateTime start, DateTime end) {
    final progress = <DateTime, bool>{};

    for (DateTime date = start;
    date.isBefore(end.add(const Duration(days: 1)));
    date = date.add(const Duration(days: 1))) {
      final habits = getHabitsForDate(date);
      final habit = habits.firstWhere(
            (h) => h.name == habitName,
        orElse: () => Habit(
          id: '',
          name: '',
          type: HabitType.build,
          color: Colors.black,
          date: date,
          isCompleted: false,
        ),
      );

      if (habit.id.isNotEmpty) {
        progress[date] = habit.isCompleted;
      }
    }

    return progress;
  }

  // Helper to get date key
  String _getDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Clear all data (for debugging/reset)
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}