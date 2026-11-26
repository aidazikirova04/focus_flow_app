import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/language_data.dart';
import '../models/todo_model.dart';

class TodoViewModel extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  String? _selectedAvatar;
  List<TodoModel> _todoItems = [];
  String _currentLanguage = 'ky';
  String _userName = 'User';
  int _totalCompletedCount = 0;
  bool _isLoading = false;

  String? get selectedAvatar => _selectedAvatar;
  List<TodoModel> get todoItems => _todoItems;
  String get currentLanguage => _currentLanguage;
  String get userName => _userName;
  int get totalCompletedCount => _totalCompletedCount;
  bool get isLoading => _isLoading;
  User? get currentUser => _supabase.auth.currentUser;

  Future<void> initApp() async {
    await loadLanguage();
    await loadProfileData();
    if (currentUser != null) {
      await fetchTodos();
    }
  }

  String translate(String key) {
    return LanguageData.translations[_currentLanguage]?[key] ?? key;
  }

  Future<void> changeLanguage(String langCode) async {
    _currentLanguage = langCode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', langCode);
  }

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('app_language') ?? 'ky';
    notifyListeners();
  }

  Future<void> setAvatar(String avatarName) async {
    _selectedAvatar = avatarName;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_avatar_name', avatarName);
  }

  Future<void> loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedAvatar = prefs.getString('user_avatar_name');
    _userName = prefs.getString('user_profile_name') ?? 'User';
    _totalCompletedCount = prefs.getInt('total_completed_tasks') ?? 0;
    notifyListeners();
  }

  Future<void> updateUserName(String newName) async {
    _userName = newName;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile_name', newName);
  }

  Future<void> incrementCompletedCount() async {
    _totalCompletedCount++;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_completed_tasks', _totalCompletedCount);
  }

  // SUPABASE: Почта менен катталуу
  Future<String?> signUp(String email, String password) async {
    try {
      await _supabase.auth.signUp(email: email.trim(), password: password.trim());
      await fetchTodos();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // SUPABASE: Почта менен кирүү
  Future<String?> signIn(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await fetchTodos();
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // SUPABASE: Аккаунттан чыгуу
  Future<void> signOut() async {
    await _supabase.auth.signOut();
    _todoItems.clear();
    notifyListeners();
  }

  // SUPABASE: Колдонуучунун бардык жазууларын жүктөө
  Future<void> fetchTodos() async {
    if (currentUser == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _supabase
          .from('todos')
          .select()
          .order('created_at', ascending: true);

      _todoItems = (response as List)
          .map((item) => TodoModel.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('Fetch error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // SUPABASE: Жаңы жазуу кошуу
  Future<void> addTodo(String title, String priority) async {
    if (currentUser == null) return;
    try {
      final response = await _supabase.from('todos').insert({
        'user_id': currentUser!.id,
        'title': title,
        'priority': priority,
        'is_done': false,
      }).select().single();

      _todoItems.add(TodoModel.fromJson(response));
      notifyListeners();
    } catch (e) {
      debugPrint('Add error: $e');
    }
  }

  // SUPABASE: Жазууну өчүрүү
  Future<void> deleteTodo(String id) async {
    final removedIndex = _todoItems.indexWhere((item) => item.id == id);
    if (removedIndex == -1) return;
    final removedItem = _todoItems[removedIndex];

    _todoItems.removeAt(removedIndex);
    notifyListeners();

    try {
      await _supabase.from('todos').delete().eq('id', id);
    } catch (e) {
      _todoItems.insert(removedIndex, removedItem);
      notifyListeners();
      debugPrint('Delete error: $e');
    }
  }

  // SUPABASE: Статусту өзгөртүү
  Future<void> toggleTodoStatus(String id) async {
    final index = _todoItems.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final oldItem = _todoItems[index];
    final newStatus = !oldItem.isDone;

    _todoItems[index] = TodoModel(
      id: oldItem.id,
      title: oldItem.title,
      priority: oldItem.priority,
      isDone: newStatus,
    );

    if (newStatus) {
      incrementCompletedCount();
    }
    notifyListeners();

    try {
      await _supabase
          .from('todos')
          .update({'is_done': newStatus})
          .eq('id', id);
    } catch (e) {
      _todoItems[index] = oldItem;
      notifyListeners();
      debugPrint('Update error: $e');
    }
  }
}
