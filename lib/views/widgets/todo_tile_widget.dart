// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../models/todo_model.dart';
import '../../view_models/todo_view_model.dart';

class TodoTileWidget extends StatelessWidget {
  final TodoModel task;
  final TodoViewModel viewModel;

  const TodoTileWidget({super.key, required this.task, required this.viewModel});

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High': return const Color(0xFFFF4D4D);
      case 'Medium': return const Color(0xFFFFB300);
      case 'Low': return const Color(0xFF2ECC71);
      default: return Colors.grey;
    }
  }

  String _getPriorityText(String priority) {
    switch (priority) {
      case 'High': return viewModel.translate('high');
      case 'Medium': return viewModel.translate('medium');
      case 'Low': return viewModel.translate('low');
      default: return viewModel.translate('low');
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskColor = _getPriorityColor(task.priority);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Dismissible(
        key: Key(task.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: Colors.redAccent.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 30),
        ),
        onDismissed: (direction) => viewModel.deleteTodo(task.id),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Transform.scale(
              scale: 1.2,
              child: Checkbox(
                value: task.isDone,
                activeColor: Colors.grey,
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                side: BorderSide(color: taskColor, width: 2),
                onChanged: (value) => viewModel.toggleTodoStatus(task.id),
              ),
            ),
            title: Text(
              task.title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                decoration: task.isDone ? TextDecoration.lineThrough : TextDecoration.none,
                color: task.isDone ? Colors.grey.shade400 : const Color(0xFF2D3436),
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: taskColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _getPriorityText(task.priority),
                style: TextStyle(color: taskColor, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
