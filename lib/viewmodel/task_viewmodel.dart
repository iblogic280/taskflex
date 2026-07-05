import 'dart:developer' as developer;
import 'dart:math';

import 'package:flutter/material.dart';

import '../database/task_database.dart';
import '../model/task_model.dart';

class TaskViewmodel extends ChangeNotifier {
  final _box = TaskDatabase.box;

  List<Task> tasks = [];

  TaskViewmodel() {
    loadTasks();
  }

  // Load tasks from Hive
  void loadTasks() {
    tasks = _box.values.toList();
    notifyListeners();
  }

  // Active tasks
  List<Task> get activeTasks =>
      tasks.where((task) => !task.isCompleted).toList();

  // Completed tasks
  List<Task> get completedTasks =>
      tasks.where((task) => task.isCompleted).toList();

  final taskNameCont = TextEditingController();

  final dateCont = TextEditingController();
  final timeCont = TextEditingController();

  bool get isValid =>
      taskNameCont.text.trim().isNotEmpty &&
      dateCont.text.isNotEmpty &&
      timeCont.text.isNotEmpty;

  void setTaskName(String? value) {
    taskNameCont.text = value ?? "";
    developer.log(value.toString());
    notifyListeners();
  }

  void setDate(DateTime? date) {
    if (date == null) return;

    final today = DateTime.now();
    final current = DateTime(today.year, today.month, today.day);

    final diff = date.difference(current).inDays;

    if (diff == 0) {
      dateCont.text = "Today";
    } else if (diff == 1) {
      dateCont.text = "Tomorrow";
    } else {
      dateCont.text = "${date.day}-${date.month}-${date.year}";
    }

    notifyListeners();
  }

  void setTime(TimeOfDay? time) {
    if (time == null) return;

    final minute = time.minute.toString().padLeft(2, "0");

    if (time.hour == 0) {
      timeCont.text = "12:$minute AM";
    } else if (time.hour < 12) {
      timeCont.text = "${time.hour}:$minute AM";
    } else if (time.hour == 12) {
      timeCont.text = "12:$minute PM";
    } else {
      timeCont.text = "${time.hour - 12}:$minute PM";
    }

    notifyListeners();
  }

  Future<void> addTask() async {
    debugPrint("ADD TASK CALLED");
    if (!isValid) return;

    final task = Task(
      id: "${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(9999)}",
      taskName: taskNameCont.text.trim(),
      date: dateCont.text,
      time: timeCont.text,
    );

    await _box.put(task.id, task);

    taskNameCont.clear();
    dateCont.clear();
    timeCont.clear();

    loadTasks();
  }

  Future<void> deleteTask(Task task) async {
    await _box.delete(task.id);
    loadTasks();
  }

  Future<void> toggleTask(Task task) async {
    task.isCompleted = !task.isCompleted;

    await _box.put(task.id, task);

    loadTasks();
  }

  Future<void> editTask({
    required Task task,
    required String taskName,
    required String date,
    required String time,
  }) async {
    debugPrint("EDIT TASK CALLED");
    task.taskName = taskName;
    task.date = date;
    task.time = time;

    await task.save();

    loadTasks();

    taskNameCont.clear();
    dateCont.clear();
    timeCont.clear();
  }
}
