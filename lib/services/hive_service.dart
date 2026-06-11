import 'package:hive_flutter/hive_flutter.dart';
import 'package:fitness_tracker_app/models/activity.dart';

class HiveService {
  static const String _boxName = 'activities';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ActivityAdapter());
    await Hive.openBox<Activity>(_boxName);
  }

  Future<void> addActivity(Activity activity) async {
    final box = Hive.box<Activity>(_boxName);
    await box.put(activity.id, activity);
  }

  Future<void> updateActivity(Activity activity) async {
    await activity.save();
  }

  Future<void> deleteActivity(String id) async {
    final box = Hive.box<Activity>(_boxName);
    await box.delete(id);
  }

  List<Activity> getActivities() {
    final box = Hive.box<Activity>(_boxName);
    final activities = box.values.toList();
    activities.sort((a, b) => b.date.compareTo(a.date));
    return activities;
  }
}
