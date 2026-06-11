import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../widgets/activity_card.dart';
import '../widgets/empty_state_widget.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ActivityProvider>(
      builder: (context, provider, child) {
        final totalWorkouts = provider.totalWorkouts;
        final totalCalories = provider.totalCaloriesBurned;
        final totalDuration = provider.totalDuration;
        final weeklyWorkouts = provider.weeklyWorkoutsCount;
        final weeklyCalories = provider.weeklyCaloriesBurned;
        final weeklyMinutes = provider.weeklyWorkoutMinutes;
        final activities = provider.activities;
        final dailyCalories = provider.dailyCaloriesForWeek;
        final weekStart = provider.weekStart;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Statistics'),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Total Progress',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Workouts',
                      value: '$totalWorkouts',
                      icon: Icons.fitness_center,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Calories',
                      value: '$totalCalories kcal',
                      icon: Icons.local_fire_department,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Minutes',
                      value: '$totalDuration min',
                      icon: Icons.timer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'This Week',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Workouts',
                      value: '$weeklyWorkouts',
                      icon: Icons.directions_run,
                      isWeekly: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Calories',
                      value: '$weeklyCalories kcal',
                      icon: Icons.whatshot,
                      isWeekly: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard(
                      context,
                      title: 'Minutes',
                      value: '$weeklyMinutes min',
                      icon: Icons.schedule,
                      isWeekly: true,
                    ),
                  ),
                ],
              ),
              if (dailyCalories.isNotEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(7, (index) {
                        final day = weekStart.add(Duration(days: index));
                        final value = dailyCalories[index];
                        final label = '${_weekdayShort(day.weekday)} ${day.day}';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              SizedBox(width: 60, child: Text(label)),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: value > 0 ? (value / 2000).clamp(0.0, 1.0) : 0.0,
                                  minHeight: 8,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(width: 60, child: Text('$value kcal', textAlign: TextAlign.end)),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Activity History',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              if (activities.isEmpty)
                const EmptyStateWidget(
                  icon: Icons.bar_chart,
                  title: 'No Statistics Yet',
                  message: 'Start logging activities to see your progress here.',
                )
              else
                ...activities.map((activity) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ActivityCard(
                      title: activity.exerciseName,
                      subtitle: '${activity.exerciseType} • ${activity.durationMinutes} min • ${activity.caloriesBurned} kcal',
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          _confirmDelete(context, provider, activity.id);
                        },
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(BuildContext context, {required String title, required String value, required IconData icon, bool isWeekly = false}) {
    return Card(
      color: isWeekly ? Theme.of(context).colorScheme.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: isWeekly ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.primary, size: 32),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, ActivityProvider provider, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Activity'),
          content: const Text('Are you sure you want to delete this activity?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                provider.deleteActivity(id);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  String _weekdayShort(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }
}
