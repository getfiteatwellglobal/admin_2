import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/task/assign_task_to_all_users.dart';
import 'package:gitfit_admin/task/completed_task_model.dart';
import 'package:gitfit_admin/task/superadmin_task_provider.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class SuperAdminCompletedTasksScreen extends StatefulWidget {
  const SuperAdminCompletedTasksScreen({Key? key}) : super(key: key);

  @override
  State<SuperAdminCompletedTasksScreen> createState() => _SuperAdminCompletedTasksScreenState();
}

class _SuperAdminCompletedTasksScreenState extends State<SuperAdminCompletedTasksScreen> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Provider.of<SuperAdminTaskProvider>(context,listen: false).fetchAllCompletedTasks();
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<SuperAdminTaskProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Completed Tasks'),
        actions: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  taskProvider.fetchAllCompletedTasks();
                },
              ),
              IconButton(onPressed: (){
                Navigator.push(context, MaterialPageRoute(builder: (context) => AssignTaskToAllUsersScreen()));
              }, icon: const Icon(Icons.add))
            ],
          ),
        ],
      ),
      body: Consumer<SuperAdminTaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.allCompletedTasks.isEmpty) {
            return const Center(child: Text('No completed tasks found'));
          }

          return ListView.builder(
            itemCount: provider.allCompletedTasks.length,
            itemBuilder: (context, index) {
              final task = provider.allCompletedTasks[index];
              return CompletedTaskCard(task: task);
            },
          );
        },
      ),
    );
  }
}

class CompletedTaskCard extends StatelessWidget {
  final CompletedTask task;

  const CompletedTaskCard({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.name,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            // Text('User ID: ${task.userId}'),
            if (task.createdAt != null)
              Text('Completed: ${DateFormat.yMd().add_jm().format(task.createdAt!)}'),
            if (task.assignedBy != null)
              Text('Assigned by: ${task.assignedBy}'),
            if (task.hasAnswers)
              TextButton(
                onPressed: () => _showTaskAnswers(context, task),
                child: const Text('View Answers'),
              ),
          ],
        ),
      ),
    );
  }

  void _showTaskAnswers(BuildContext context, CompletedTask task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.name),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: task.questions.length,
            itemBuilder: (context, index) {
              final question = task.questions[index];
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question.questionText,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(question.answer ?? 'No answer provided'),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
