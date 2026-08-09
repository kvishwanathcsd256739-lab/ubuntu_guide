import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_manager.dart';
import 'data/repositories/learning_repository_impl.dart';
import 'services/learning/learning_controller.dart';
import 'features/navigation_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
              : NavigationShell(controller: _learningController),
        );
      },
    );
  }
}
