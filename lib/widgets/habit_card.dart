import 'package:flutter/material.dart';
import '../models/habit.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  const HabitCard({
    super.key,
    required this.habit,
    required this.onToggle,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final card = Card(
      elevation: habit.isCompleted ? 1 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: habit.isCompleted
              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
              : null,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: habit.color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              habit.type == HabitType.build
                  ? Icons.trending_up
                  : Icons.block,
              color: habit.color,
              size: 24,
            ),
          ),
          title: Text(
            habit.name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              decoration: habit.isCompleted
                  ? TextDecoration.lineThrough
                  : null,
              decorationThickness: 2,
              color: habit.isCompleted
                  ? theme.colorScheme.onSurface.withOpacity(0.6)
                  : null,
            ),
          ),
          subtitle: habit.description != null
              ? Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              habit.description!,
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          )
              : null,
          trailing: Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: habit.isCompleted,
              onChanged: (_) => onToggle(),
              activeColor: habit.color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ),
    );

    // If onDelete is provided, wrap with Dismissible
    if (onDelete != null) {
      return Dismissible(
        key: Key(habit.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.red.shade400,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.delete,
            color: Colors.white,
            size: 28,
          ),
        ),
        confirmDismiss: (direction) async {
          // onDelete will handle showing the dialog
          onDelete!();
          return false; // Don't actually dismiss, let the dialog handle it
        },
        child: card,
      );
    }

    return card;
  }
}