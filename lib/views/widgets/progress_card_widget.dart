import 'package:flutter/material.dart';
import '../../view_models/todo_view_model.dart';

class ProgressCardWidget extends StatelessWidget {
  final TodoViewModel viewModel;

  const ProgressCardWidget({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final totalTasks = viewModel.todoItems.length;
    final completedTasks = viewModel.todoItems.where((item) => item.isDone).length;
    final double progressPercentage = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4158D0), Color(0xFFC850C0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            viewModel.translate('progress_title'),
            style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Text(
            progressPercentage == 1.0 
                ? viewModel.translate('progress_done') 
                : viewModel.translate('progress_wait'),
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completedTasks / $totalTasks ${viewModel.translate('tasks_done_count')}',
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold),
              ),
              Text(
                '${(progressPercentage * 100).toInt()}%',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressPercentage,
              backgroundColor: Colors.white24,
              color: Colors.white,
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
}
