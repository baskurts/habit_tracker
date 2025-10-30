import 'package:flutter/material.dart';
import '../utils/date_utils.dart' as date_utils;
import '../screens/monthly_tab.dart';

class MonthlyHabitCard extends StatelessWidget {
  final String habitName;
  final DateTime currentMonth;
  final Map<DateTime, HabitData> progress;

  const MonthlyHabitCard({
    super.key,
    required this.habitName,
    required this.currentMonth,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthDays = date_utils.DateUtils.getMonthDays(currentMonth);
    final completedDays = progress.values.where((data) => data.isCompleted).length;
    final totalDays = progress.length;
    final percentage = totalDays > 0 ? (completedDays / totalDays * 100).round() : 0;

    // Get the habit color (use first found color or default)
    final habitColor = progress.values.isNotEmpty
        ? progress.values.first.color
        : theme.colorScheme.primary;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Habit name with color indicator
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: habitColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    habitName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Calendar grid header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day) {
                return SizedBox(
                  width: 30,
                  child: Center(
                    child: Text(
                      day,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),

            // Calendar grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemCount: monthDays.length,
              itemBuilder: (context, index) {
                final date = monthDays[index];

                if (date == null) {
                  return const SizedBox.shrink();
                }

                // Get the habit data for this specific date
                // Normalize the date to remove time component for proper comparison
                final normalizedDate = DateTime(date.year, date.month, date.day);
                HabitData? habitData;

                // Find the habit data for this date
                for (final entry in progress.entries) {
                  final entryDate = DateTime(entry.key.year, entry.key.month, entry.key.day);
                  if (entryDate == normalizedDate) {
                    habitData = entry.value;
                    break;
                  }
                }

                final isCompleted = habitData?.isCompleted ?? false;
                final dayColor = habitData?.color ?? habitColor;
                final isToday = date_utils.DateUtils.isSameDay(date, DateTime.now());
                final hasHabit = habitData != null;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? dayColor.withOpacity(0.85) // Use the habit's color when completed
                        : hasHabit
                        ? theme.colorScheme.surfaceVariant.withOpacity(0.7) // Show as tracked but not completed
                        : theme.colorScheme.surfaceVariant.withOpacity(0.3), // No habit for this day
                    borderRadius: BorderRadius.circular(4),
                    border: isToday
                        ? Border.all(
                      color: theme.colorScheme.primary,
                      width: 2,
                    )
                        : null,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          date.day.toString(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                            color: isCompleted
                                ? Colors.white
                                : theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                        if (isCompleted)
                          Container(
                            margin: const EdgeInsets.only(top: 1),
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // Footer with stats
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Text(
                        '$percentage%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: habitColor,
                        ),
                      ),
                      Text(
                        'Completion',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: theme.colorScheme.outline.withOpacity(0.3),
                  ),
                  Column(
                    children: [
                      Text(
                        completedDays.toString(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: habitColor,
                        ),
                      ),
                      Text(
                        'Days completed',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}