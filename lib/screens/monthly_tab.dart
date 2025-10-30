import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/storage_service.dart';
import '../utils/date_utils.dart' as date_utils;
import '../widgets/monthly_habit_card.dart';

class MonthlyTab extends StatefulWidget {
  const MonthlyTab({super.key});

  @override
  State<MonthlyTab> createState() => _MonthlyTabState();
}

class _MonthlyTabState extends State<MonthlyTab> with AutomaticKeepAliveClientMixin {
  final StorageService _storage = StorageService.instance;
  DateTime _currentMonth = DateTime.now();
  Map<String, Map<DateTime, HabitData>> _monthlyProgress = {};

  // Remove keep alive to ensure refresh
  @override
  bool get wantKeepAlive => false;

  @override
  void initState() {
    super.initState();
    _loadMonthlyData();
  }

  @override
  void didUpdateWidget(MonthlyTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadMonthlyData();
  }

  // Called when tab becomes visible
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadMonthlyData();
  }

  void _loadMonthlyData() {
    final monthStart = date_utils.DateUtils.getMonthStart(_currentMonth);
    final monthEnd = date_utils.DateUtils.getMonthEnd(_currentMonth);

    final habits = _storage.getHabitsForDateRange(monthStart, monthEnd);
    final progress = <String, Map<DateTime, HabitData>>{};

    for (final habit in habits) {
      if (!progress.containsKey(habit.name)) {
        progress[habit.name] = {};
      }
      // Store each habit instance with its completion status and color
      progress[habit.name]![habit.date] = HabitData(
        isCompleted: habit.isCompleted,
        color: habit.color,
      );
    }

    if (mounted) {
      setState(() {
        _monthlyProgress = progress;
      });
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _currentMonth = DateTime(
        _currentMonth.year,
        _currentMonth.month + delta,
      );
    });
    _loadMonthlyData();
  }

  String _getMonthYearText() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_currentMonth.month - 1]} ${_currentMonth.year}';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header with month navigation
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                    iconSize: 32,
                  ),
                  Column(
                    children: [
                      Text(
                        'Monthly Overview',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getMonthYearText(),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right),
                    iconSize: 32,
                  ),
                ],
              ),
            ),

            // Monthly habit cards
            Expanded(
              child: _monthlyProgress.isEmpty
                  ? _buildEmptyState(theme)
                  : _buildMonthlyList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_month,
            size: 80,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits this month',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add habits from the Today tab',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyList() {
    return RefreshIndicator(
      onRefresh: () async {
        _loadMonthlyData();
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _monthlyProgress.length,
        itemBuilder: (context, index) {
          final habitName = _monthlyProgress.keys.elementAt(index);
          final progress = _monthlyProgress[habitName]!;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: MonthlyHabitCard(
              habitName: habitName,
              currentMonth: _currentMonth,
              progress: progress,
            ),
          );
        },
      ),
    );
  }
}

class HabitData {
  final bool isCompleted;
  final Color color;

  HabitData({
    required this.isCompleted,
    required this.color,
  });
}