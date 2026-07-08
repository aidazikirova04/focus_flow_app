import 'package:flutter/material.dart';
import 'package:focus_flow_app/views/splash/splash_page.dart';
import 'package:provider/provider.dart';
import 'view_models/todo_view_model.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final viewModel = TodoViewModel();
  await viewModel.initStorage(); 

  runApp(
    ChangeNotifierProvider<TodoViewModel>.value(
      value: viewModel, 
      child: const FocusFlowApp(),
    ),
  );
}

class FocusFlowApp extends StatelessWidget {
  const FocusFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FocusFlow',
      
     
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light, // Ачык режим
        ),
        useMaterial3: true,
      ),

      // Телефон караңгы режимге өткөндө бул түстөр автоматтык түрдө иштей баштайт
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark, // Караңгы режим
          surface: const Color(0xFF1E1E2E), // Карточкалардын караңгы фону
        ),
        scaffoldBackgroundColor: const Color(0xFF121214), // экрандын кара фону
        useMaterial3: true,
      ),

      
      themeMode: ThemeMode.system, 

      home: const SplashPage(),
    );
  }
}
