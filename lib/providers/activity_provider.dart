import 'package:flutter/foundation.dart';
import '../models/activity.dart';
import '../services/hive_service.dart';
import 'package:uuid/uuid.dart';

class ActivityProvider extends ChangeNotifier {
  final HiveService _hiveService = HiveService();
  List<Activity> _activities = [];

  List<Activity> get activities => _activities;

  ActivityProvider() {
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    _activities = _hiveService.getActivities();
    notifyListeners();
  }

  Future<void> addActivity({
    required String exerciseName,
    required String exerciseType,
    required int durationMinutes,
    required int caloriesBurned,
    required DateTime date,
  }) async {
    final activity = Activity(
      id: Uuid().v4(),
      exerciseName: exerciseName,
      exerciseType: exerciseType,
      durationMinutes: durationMinutes,
      caloriesBurned: caloriesBurned,
      date: date,
    );
    await _hiveService.addActivity(activity);
    await _loadActivities();
  }

  Future<void> updateActivity(Activity updated) async {
    await _hiveService.updateActivity(updated);
    await _loadActivities();
  }

  Future<void> deleteActivity(String id) async {
    await _hiveService.deleteActivity(id);
    await _loadActivities();
  }

  int get todayWorkoutsCount {
    final today = DateTime.now();
    return _activities.where((a) => a.date.year == today.year && a.date.month == today.month && a.date.day == today.day).length;
  }

  int get todayCaloriesBurned {
    final today = DateTime.now();
    return _activities.where((a) => a.date.year == today.year && a.date.month == today.month && a.date.day == today.day).fold(0, (sum, a) => sum + a.caloriesBurned);
  }

  int get todayWorkoutMinutes {
    final today = DateTime.now();
    return _activities.where((a) => a.date.year == today.year && a.date.month == today.month && a.date.day == today.day).fold(0, (sum, a) => sum + a.durationMinutes);
  }

  int get totalWorkouts => _activities.length;

  int get totalCaloriesBurned => _activities.fold(0, (sum, a) => sum + a.caloriesBurned);

  int get totalDuration => _activities.fold(0, (sum, a) => sum + a.durationMinutes);

  int get weeklyWorkoutsCount {
    final weekStart = _weekStart;
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _activities.where((a) => a.date.isAfter(weekStart.subtract(const Duration(seconds: 1))) && a.date.isBefore(weekEnd)).length;
  }

  int get weeklyCaloriesBurned {
    final weekStart = _weekStart;
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _activities.where((a) => a.date.isAfter(weekStart.subtract(const Duration(seconds: 1))) && a.date.isBefore(weekEnd)).fold(0, (sum, a) => sum + a.caloriesBurned);
  }

  int get weeklyWorkoutMinutes {
    final weekStart = _weekStart;
    final weekEnd = weekStart.add(const Duration(days: 7));
    return _activities.where((a) => a.date.isAfter(weekStart.subtract(const Duration(seconds: 1))) && a.date.isBefore(weekEnd)).fold(0, (sum, a) => sum + a.durationMinutes);
  }

  DateTime get weekStart => _weekStart;

  List<int> get dailyCaloriesForWeek => _computeDailyCaloriesForWeek();

  List<int> _computeDailyCaloriesForWeek() {
    final weekStart = _weekStart;
    final dailyCalories = <int>[];

    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dayCalories = _activities
          .where((a) => a.date.year == day.year && a.date.month == day.month && a.date.day == day.day)
          .fold(0, (sum, a) => sum + a.caloriesBurned);
      dailyCalories.add(dayCalories);
    }
    return dailyCalories;
  }

  DateTime get _weekStart {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - (now.weekday - 1));
  }
}
