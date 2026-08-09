import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_manager.dart';
import 'data/repositories/learning_repository_impl.dart';
import 'services/learning/learning_controller.dart';
import 'features/auth/screens/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  final customUrl = prefs.getString('supabase_url');
  final customKey = prefs.getString('supabase_anon_key');

  final url = (customUrl != null && customUrl.isNotEmpty) ? customUrl : SupabaseConfig.url;
  final anonKey = (customKey != null && customKey.isNotEmpty) ? customKey : SupabaseConfig.anonKey;

  await Supabase.initialize(
    url: url,
    anonKey: anonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final LearningController _learningController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize repository and controller
    final repository = LearningRepositoryImpl();
    _learningController = LearningController(repository);
    _initController();
  }

  Future<void> _initController() async {
    await _learningController.initialize();
    setState(() {
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder enables dynamic theme switching
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeModeNotifier,
      builder: (context, currentThemeMode, _) {
        return MaterialApp(
          title: 'Ubuntu Smart Tutor',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentThemeMode,
          home: !_isInitialized
              ? const Scaffold(
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.terminal,
                          size: 64,
                          color: Color(0xFFE95420),
                        ),
                        SizedBox(height: 16),
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE95420)),
                        ),
                      ],
                    ),
                  ),
                )
              : AuthGate(controller: _learningController),
        );
      },
    );
  }
}
