import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo_list/constants/constants.dart';
import 'package:todo_list/model/task_model.dart';
import 'package:todo_list/viewmodel/task_viewmodel.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: secondary,
      appBar: AppBar(
        backgroundColor: primary,
        title: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: Colors.white,
              child: const Icon(Icons.check, size: 20),
            ),
            const SizedBox(width: 10),
            const Text(
              "To Do List",
              style: TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      body: Consumer<TaskViewmodel>(
        builder: (context, taskProvider, _) {
          if (taskProvider.tasks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.task_alt, size: 80, color: Colors.white54),
                  SizedBox(height: 10),
                  Text(
                    "No Tasks Yet",
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Tap + to create your first task",
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                TaskSection(
                  title: "📋 Active",
                  tasks: taskProvider.activeTasks,
                ),

                TaskSection(
                  title: "✔ Completed",
                  tasks: taskProvider.completedTasks,
                ),

                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: const CustomFAB(),
    );
  }
}

class TaskWidget extends StatelessWidget {
  const TaskWidget({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskViewmodel>(context, listen: false);

    return Card(
      color: primary,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) {
            taskProvider.toggleTask(task);
          },
        ),

        title: Text(
          task.taskName,
          style: TextStyle(
            color: task.isCompleted ? Colors.white54 : Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
          ),
        ),

        subtitle: Text(
          "${task.date}, ${task.time}",
          style: TextStyle(color: task.isCompleted ? Colors.white38 : textBlue),
        ),

        trailing: IconButton(
          icon: const Icon(Icons.chevron_right, color: Colors.white38),
          onPressed: () {
            showModalBottomSheet(
              context: context,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (_) {
                return SafeArea(
                  child: Wrap(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit),
                        title: const Text("Edit Task"),
                        onTap: () {
                          Navigator.pop(context);

                          final provider = context.read<TaskViewmodel>();

                          provider.taskNameCont.text = task.taskName;
                          provider.dateCont.text = task.date;
                          provider.timeCont.text = task.time;

                          showDialog(
                            context: context,
                            builder: (_) => CustomDialog(task: task),
                          );
                        },
                      ),

                      ListTile(
                        leading: const Icon(Icons.delete, color: Colors.red),
                        title: const Text(
                          "Delete Task",
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () async {
                          Navigator.pop(context);

                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Delete Task"),
                              content: Text('Delete "${task.taskName}"?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("Delete"),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            taskProvider.deleteTask(task);
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class TaskSection extends StatelessWidget {
  const TaskSection({super.key, required this.title, required this.tasks});

  final String title;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
          child: Text(
            "$title (${tasks.length})",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        ...tasks.map(
          (task) => Column(
            children: [
              TaskWidget(task: task),
              const Divider(color: Colors.transparent, height: 4),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomFAB extends StatelessWidget {
  const CustomFAB({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Colors.blue,
      shape: const CircleBorder(),
      onPressed: () {
        showDialog(context: context, builder: (_) => const CustomDialog());
      },
      child: const Icon(Icons.add, size: 40, color: Colors.white),
    );
  }
}

class CustomDialog extends StatelessWidget {
  final Task? task;

  const CustomDialog({super.key, this.task});

  @override
  Widget build(BuildContext context) {
    double sh = MediaQuery.sizeOf(context).height;
    double sw = MediaQuery.sizeOf(context).width;

    final taskProvider = Provider.of<TaskViewmodel>(context, listen: false);

    return Dialog(
      backgroundColor: secondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
      child: SizedBox(
        height: sh * .5,
        width: sw * .8,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: sw * .05,
            vertical: sh * .02,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    task == null ? "New Task" : "Edit Task",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  "What has to be done?",
                  style: TextStyle(color: Colors.blue.shade100),
                ),

                CustomTextfield(
                  hint: "Enter a Task",
                  controller: taskProvider.taskNameCont,
                  onChanged: taskProvider.setTaskName,
                ),

                const SizedBox(height: 50),

                const Text("Due Date", style: TextStyle(color: textBlue)),

                CustomTextfield(
                  hint: "Enter a Date",
                  readOnly: true,
                  icon: Icons.calendar_month,
                  controller: taskProvider.dateCont,
                  onTap: () async {
                    DateTime? date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030, 12, 31),
                    );

                    taskProvider.setDate(date);
                  },
                ),

                const SizedBox(height: 10),

                CustomTextfield(
                  hint: "Enter a Time",
                  readOnly: true,
                  icon: Icons.timer,
                  controller: taskProvider.timeCont,
                  onTap: () async {
                    TimeOfDay? time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );

                    taskProvider.setTime(time);
                  },
                ),

                const SizedBox(height: 30),

                Consumer<TaskViewmodel>(
                  builder: (context, taskProvider, _) {
                    return Align(
                      alignment: Alignment.center,
                      child: ElevatedButton(
                        onPressed: taskProvider.isValid
                            ? () async {
                                if (task == null) {
                                  await taskProvider.addTask();
                                } else {
                                  await taskProvider.editTask(
                                    task: task!,
                                    taskName: taskProvider.taskNameCont.text
                                        .trim(),
                                    date: taskProvider.dateCont.text,
                                    time: taskProvider.timeCont.text,
                                  );
                                }

                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                        child: Text(
                          task == null ? "Create" : "Save Changes",
                          style: const TextStyle(color: primary),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CustomTextfield extends StatelessWidget {
  const CustomTextfield({
    super.key,
    required this.hint,
    this.icon,
    this.onTap,
    this.readOnly = false,
    this.onChanged,
    this.controller,
  });

  final String hint;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool readOnly;
  final void Function(String)? onChanged;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: TextField(
        readOnly: readOnly,
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          suffixIcon: InkWell(
            onTap: onTap,
            child: Icon(icon, color: Colors.white),
          ),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
