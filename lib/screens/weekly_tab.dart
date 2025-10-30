import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../utils/date_utils.dart' as date_utils;
import '../widgets/weekly_habit_card.dart';

class WeeklyTab extends StatefulWidget {
  const WeeklyTab({super.key});

  @override
  State<WeeklyTab> createState() => _WeeklyTabState();
}

class _WeeklyTabState extends State<WeeklyTab> with AutomaticKeepAliveClientMixin {
  final StorageService _storage = StorageService.instance;
  DateTime _currentWeek = DateTime.now();
  Map<String, Map<DateTime, bool>> _weeklyProgress = {};

  // Remove keep alive to ensure refresh
  @override
  bool get wantKeepAlive => false;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  @override
  void didUpdateWidget(WeeklyTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadWeeklyData();
  }

  // Called when tab becomes visible
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadWeeklyData();
  }

  void _loadWeeklyData() {
    final weekStart = date_utils.DateUtils.getWeekStart(_currentWeek);
    final weekEnd = date_utils.DateUtils.getWeekEnd(_currentWeek);

    final habitNames = _storage.getUniqueHabitNames(weekStart, weekEnd);
    final progress = <String, Map<DateTime, bool>>{};

    for (final name in habitNames) {
      progress[name] = _storage.getHabitProgress(name, weekStart, weekEnd);
    }

    if (mounted) {
      setState(() {
        _weeklyProgress = progress;
      });
    }
  }

  String _getWeekRangeText() {
    final weekStart = date_utils.DateUtils.getWeekStart(_currentWeek);
    final weekEnd = date_utils.DateUtils.getWeekEnd(_currentWeek);

    final startMonth = _getMonthName(weekStart.month);
    final endMonth = _getMonthName(weekEnd.month);

    if (startMonth == endMonth) {
      return '$startMonth ${weekStart.day} - ${weekEnd.day}';
    } else {
      return '$startMonth ${weekStart.day} - $endMonth ${weekEnd.day}';
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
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
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'Weekly Overview',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getWeekRangeText(),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

            // Weekly progress
            Expanded(
              child: _weeklyProgress.isEmpty
                  ? _buildEmptyState(theme)
                  : _buildWeeklyList(),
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
            Icons.calendar_view_week,
            size: 80,
            color: theme.colorScheme.onSurface.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No habits this week',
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

  Widget _buildWeeklyList() {
    final weekDates = date_utils.DateUtils.getWeekDates(_currentWeek);

    return RefreshIndicator(
      onRefresh: () async {
        _loadWeeklyData();
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _weeklyProgress.length,
        itemBuilder: (context, index) {
          final habitName = _weeklyProgress.keys.elementAt(index);
          final progress = _weeklyProgress[habitName]!;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WeeklyHabitCard(
              habitName: habitName,
              weekDates: weekDates,
              progress: progress,
            ),
          );
        },
      ),
    );
  }
}