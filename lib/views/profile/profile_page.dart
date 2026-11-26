import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/todo_view_model.dart';
import '../auth/auth_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const List<Map<String, dynamic>> avatars = [
    {'icon': Icons.rocket_launch_rounded, 'color': Colors.orangeAccent, 'name': 'rocket'},
    {'icon': Icons.local_fire_department_rounded, 'color': Colors.redAccent, 'name': 'fire'},
    {'icon': Icons.star_rounded, 'color': Colors.amber, 'name': 'star'},
    {'icon': Icons.pets_rounded, 'color': Colors.purpleAccent, 'name': 'pet'},
  ];

  IconData _getAvatarIcon(String name) {
    return avatars.firstWhere((a) => a['name'] == name, orElse: () => avatars[0])['icon'];
  }

  Color _getAvatarColor(String name) {
    return avatars.firstWhere((a) => a['name'] == name, orElse: () => avatars[0])['color'];
  }

  void _showAvatarPicker(BuildContext context, TodoViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                viewModel.translate('choose_avatar'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: avatars.map((avatar) {
                  return InkWell(
                    onTap: () {
                      viewModel.setAvatar(avatar['name']);
                      Navigator.pop(context);
                    },
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: (avatar['color'] as Color).withValues(alpha: 0.2),
                      child: Icon(avatar['icon'], size: 35, color: avatar['color']),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showEditNameDialog(BuildContext context, TodoViewModel viewModel) {
    final controller = TextEditingController(text: viewModel.userName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(viewModel.translate('change_name_title')),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: viewModel.translate('input_name_hint'),
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(viewModel.translate('btn_cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                viewModel.updateUserName(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: Text(viewModel.translate('btn_save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TodoViewModel>();
    final userEmail = viewModel.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(
          viewModel.translate('profile_title'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () => _showAvatarPicker(context, viewModel),
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: viewModel.selectedAvatar != null
                              ? _getAvatarColor(viewModel.selectedAvatar!).withValues(alpha: 0.2)
                              : Colors.blueAccent.withValues(alpha: 0.2),
                          child: Icon(
                            viewModel.selectedAvatar != null
                                ? _getAvatarIcon(viewModel.selectedAvatar!)
                                : Icons.person_rounded,
                            size: 65,
                            color: viewModel.selectedAvatar != null
                                ? _getAvatarColor(viewModel.selectedAvatar!)
                                : Colors.blueAccent,
                          ),
                        ),
                        const Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            radius: 16,
                            backgroundColor: Colors.blueAccent,
                            child: Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        viewModel.userName,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_rounded, size: 20, color: Colors.grey),
                        onPressed: () => _showEditNameDialog(context, viewModel),
                      ),
                    ],
                  ),
                  if (userEmail.isNotEmpty)
                    Text(
                      userEmail,
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF11998e), Color(0xFF38ef7d)]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          viewModel.translate('all_time_completed'),
                          style: const TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          viewModel.translate('tasks_conquered'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${viewModel.totalCompletedCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(
                  viewModel.translate('btn_logout'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  await viewModel.signOut();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const AuthPage()),
                    (route) => false,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
