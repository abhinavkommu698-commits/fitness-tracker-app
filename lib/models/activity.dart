import 'package:hive/hive.dart';

part 'activity.g.dart';

@HiveType(typeId: 0)
class Activity extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String exerciseName;

  @HiveField(2)
  String exerciseType;

  @HiveField(3)
  int durationMinutes;

  @HiveField(4)
  int caloriesBurned;

  @HiveField(5)
  DateTime date;

  Activity({
    required this.id,
    required this.exerciseName,
    required this.exerciseType,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.date,
  });
}
