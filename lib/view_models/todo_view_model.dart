// ignore_for_file: unused_element, prefer_final_fields

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo_model.dart'; 
import '../models/language_data.dart'; 

class TodoViewModel extends ChangeNotifier {
  String? _profileImagePath;
  String? _selectedAvatar; // Тандалган аватардын аты сакталат
  List<TodoModel> _todoItems = [];
  String _currentLanguage = 'ky'; // Баштапкы тил — кыргызча
  String _userName = 'User';
  int _totalCompletedCount = 0; // Жалпы аткарылган иштердин тарыхы

  String? get profileImagePath => _profileImagePath;
  String? get selectedAvatar => _selectedAvatar;
  List<TodoModel> get todoItems => _todoItems;
  String get currentLanguage => _currentLanguage;
  String get userName => _userName;
  int get totalCompletedCount => _totalCompletedCount;

  // Базаны жүктөө
  Future<void> initStorage() async {
    await loadTasks();
    await loadLanguage(); 
    await loadProfileData(); 
  }

  // ОҢДОЛДУ: Аватарды коопсуз сактоо функциясы өзүнчө бөлүндү жана аты setAvatar болду
  Future<void> setAvatar(String avatarName) async {
    _selectedAvatar = avatarName;
    _profileImagePath = null; // Эгер аватар тандалса, галереядагы сүрөттү тазалайбыз
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_avatar_name', avatarName);
    await prefs.remove('user_profile_image'); // Эски сүрөттү базадан өчүрөбүз
  }

  // Профиль маалыматын жүктөө
  Future<void> loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedAvatar = prefs.getString('user_avatar_name');
    _userName = prefs.getString('user_profile_name') ?? 'User';
    _totalCompletedCount = prefs.getInt('total_completed_tasks') ?? 0;
    notifyListeners();
  }

  // Тилди которуп берүүчү атайын функция
  String translate(String key) {
    return LanguageData.translations[_currentLanguage]?[key] ?? key;
  }

  // Тилди алмаштыруу
  Future<void> changeLanguage(String langCode) async {
    _currentLanguage = langCode;
    notifyListeners(); // Экранды жаңылайт
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', langCode);
  }

  // Сакталган тилди жүктөө
  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('app_language') ?? 'ky';
    notifyListeners();
  }

  // МААЛЫМАТТЫ ТЕЛЕФОНГО САКТОО
  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(
      _todoItems.map((item) => item.toJson()).toList(),
    );
    await prefs.setString('tasks_key', encodedData);
  }

  // МААЛЫМАТТЫ ТЕЛЕФОНДОН ЖҮКТӨӨ
  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedData = prefs.getString('tasks_key');
    
    if (savedData != null) {
      final List<dynamic> decodedData = jsonDecode(savedData);
      _todoItems = decodedData.map((item) => TodoModel.fromJson(item)).toList();
      notifyListeners(); 
    }
  }

  // Аты-жөнүн өзгөртүү жана сактоо
  Future<void> updateUserName(String newName) async {
    _userName = newName;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_profile_name', newName);
  }

  // Тарыхка +1 кошуу
  Future<void> incrementCompletedCount() async {
    _totalCompletedCount++;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_completed_tasks', _totalCompletedCount);
  }

  // ПАРОЛДУ ТЕЛЕФОНДУН ЭСИНЕ САКТОО
  Future<void> savePinCode(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_pin_code', pin);
  }

  // САКТАЛГАН ПАРОЛДУ ТЕКШЕРИП ОКУУ
  Future<String?> getPinCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('app_pin_code');
  }

  // ЖАҢЫ ИШ КОШУУ
  void addTodo(String title, String priority) {
    final newTodo = TodoModel(
      id: DateTime.now().toString(),
      title: title,
      priority: priority,
    );
    _todoItems.add(newTodo);
    notifyListeners();
    saveTasks(); 
  }

  // ИШТИ ӨЧҮРҮҮ
  void deleteTodo(String id) {
    _todoItems.removeWhere((item) => item.id == id);
    notifyListeners();
    saveTasks(); 
  }

  // ИШТИН СТАТУСУН ӨЗГӨРТҮҮ
  void toggleTodoStatus(String id) {
    final index = _todoItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      _todoItems[index] = TodoModel(
        id: _todoItems[index].id,
        title: _todoItems[index].title,
        priority: _todoItems[index].priority,
        isDone: !_todoItems[index].isDone,
      );
      
      if (_todoItems[index].isDone) {
        incrementCompletedCount();
      }

      notifyListeners();
      saveTasks(); 
    }
  }
}
