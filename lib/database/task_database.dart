import 'package:hive_ce_flutter/adapters.dart';
import 'package:todo_list/model/task_model.dart';

class TaskDatabase {
  static const String boxName = "tasks";

  static Future<void> initialize() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TaskAdapter());

    await Hive.openBox<Task>(boxName);
  }

  static Box<Task> get box => Hive.box<Task>(boxName);
}
