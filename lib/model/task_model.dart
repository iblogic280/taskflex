import 'package:hive_ce/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String taskName;

  @HiveField(2)
  String date;

  @HiveField(3)
  String time;

  @HiveField(4)
  bool isCompleted;

  Task({
    required this.id,
    required this.taskName,
    required this.date,
    required this.time,
    this.isCompleted = false,
  });
}
