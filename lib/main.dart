import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo_list/database/task_database.dart';
import 'package:todo_list/screen/splash_screen.dart';
import 'package:todo_list/viewmodel/task_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await TaskDatabase.initialize();

  runApp(const TodoList());
}

class TodoList extends StatelessWidget {
  const TodoList({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaskViewmodel(),
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      ),
    );
  }
}
