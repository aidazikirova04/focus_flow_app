import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'view_models/todo_view_model.dart';
import 'views/splash/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

   await Supabase.initialize(
    url: 'https://egubxcvaontfdetcejqr.supabase.co',
    anonKey: 'sb_publishable_f7msHdggb7jyIVdXS-DmcQ_bsODxjbS',
  );


  final viewModel = TodoViewModel();
  await viewModel.initApp();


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
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
          surface: const Color(0xFF1E1E2E),
        ),
        scaffoldBackgroundColor: const Color(0xFF121214),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const SplashPage(),
    );
  }
}
