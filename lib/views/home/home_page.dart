import 'package:flutter/material.dart';
import 'package:focus_flow_app/views/profile/profile_page.dart';
import 'package:provider/provider.dart';
import '../../view_models/todo_view_model.dart';
import '../widgets/progress_card_widget.dart'; 
import '../widgets/todo_tile_widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Маанилүүлүккө карап түс тандаган функция (Бул баскычтар кооз жаныш үчүн керек)
  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High': return const Color(0xFFFF4D4D);
      case 'Medium': return const Color(0xFFFFB300);
      case 'Low': return const Color(0xFF2ECC71);
      default: return Colors.grey;
    }
  }

  // Тексттерди которуу функциясы
  String _getPriorityText(BuildContext context, String priority) {
    final viewModel = Provider.of<TodoViewModel>(context, listen: false);
    switch (priority) {
      case 'High': return viewModel.translate('high');
      case 'Medium': return viewModel.translate('medium');
      case 'Low': return viewModel.translate('low');
      default: return viewModel.translate('low');
    }
  }

  void _showAddTaskSheet(BuildContext context, TodoViewModel viewModel) {
    final TextEditingController textController = TextEditingController();

    String selectedPriority = 'Medium'; 

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 24, left: 24, right: 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    viewModel.translate('add_task_title'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2D3436)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: textController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: viewModel.translate('input_hint'),
                      prefixIcon: const Icon(Icons.edit_note_rounded, color: Colors.blueAccent),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(viewModel.translate('priority_title'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  
                 
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['High', 'Medium', 'Low'].map((priority) {
                      final isSelected = selectedPriority == priority;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: InkWell(
                            onTap: () {
                              setModalState(() {
                                selectedPriority = priority; // Колдонуучу басканда маани өзгөрөт
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? _getPriorityColor(priority) : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _getPriorityText(context, priority),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.grey.shade600,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 25),
                  
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      if (textController.text.isNotEmpty) {
                        
                        viewModel.addTodo(textController.text, selectedPriority);
                        Navigator.pop(context);
                      }
                    },
                    child: Text(viewModel.translate('btn_add'), 
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TodoViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
         appBar: AppBar(
        title: Text(viewModel.translate('app_title'), 
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 26)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        // ЖАҢЫ ПРОФИЛЬ БАСКЫЧЫ:
        leading: IconButton(
          icon: const Icon(Icons.account_circle_rounded, color: Colors.blueAccent, size: 28),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfilePage()),
            );
          },
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language_rounded, color: Colors.blueAccent, size: 28),
            onSelected: (langCode) => viewModel.changeLanguage(langCode),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'ky', child: Text('Кыргызча 🇰🇬')),
              const PopupMenuItem(value: 'ru', child: Text('Русский 🇷🇺')),
              const PopupMenuItem(value: 'en', child: Text('English 🇬🇧')),
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          ProgressCardWidget(viewModel: viewModel),
          Expanded(
            child: viewModel.todoItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.rocket_launch_rounded, size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Text(
                            viewModel.translate('empty_list'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey.shade500, fontSize: 15, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: viewModel.todoItems.length,
                    itemBuilder: (context, index) {
                      return TodoTileWidget(
                        task: viewModel.todoItems[index],
                        viewModel: viewModel,
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Container(
        height: 65, width: 65,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Color(0xFF4158D0), Color(0xFFC850C0)]),
        ),
        child: FloatingActionButton(
          onPressed: () => _showAddTaskSheet(context, viewModel),
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: const Icon(Icons.add_rounded, size: 32, color: Colors.white),
        ),
      ),
    );
  }
}
