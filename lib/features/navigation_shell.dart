import 'package:flutter/material.dart';
import '../services/learning/learning_controller.dart';
import 'home/home_screen.dart';
import 'learning/learning_path_screen.dart';
import 'terminal/terminal_screen.dart';
import 'tutor/tutor_screen.dart';
import 'review/review_screen.dart';
import 'profile/profile_screen.dart';

class NavigationShell extends StatefulWidget {
  final LearningController controller;

  const NavigationShell({super.key, required this.controller});

  @override
  State<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<NavigationShell> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(controller: widget.controller),
      LearningPathScreen(controller: widget.controller),
      const TerminalScreen(),
      const TutorScreen(),
      ReviewScreen(controller: widget.controller),
      ProfileScreen(controller: widget.controller),
    ];
  }

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= 768;
    final theme = Theme.of(context);

    // Main layout
    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            // Sidebar Navigation
            Container(
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: theme.colorScheme.outline,
                    width: 1,
                  ),
                ),
              ),
              child: NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onDestinationSelected,
                labelType: NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24.0),
                  child: Image.asset(
                    'assets/ubuntu_logo.png', // Fallback to icon if missing
                    width: 32,
                    height: 32,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.terminal,
                        color: Color(0xFFE95420),
                        size: 32,
                      );
                    },
                  ),
                ),
                destinations: const [
                  NavigationRailDestination(
                    icon: Icon(Icons.dashboard_outlined),
                    selectedIcon: Icon(Icons.dashboard),
                    label: Text('Dashboard'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.menu_book_outlined),
                    selectedIcon: Icon(Icons.menu_book),
                    label: Text('Learning'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.terminal_outlined),
                    selectedIcon: Icon(Icons.terminal),
                    label: Text('Terminal'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.psychology_outlined),
                    selectedIcon: Icon(Icons.psychology),
                    label: Text('AI Tutor'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.autorenew_outlined),
                    selectedIcon: Icon(Icons.autorenew),
                    label: Text('Review'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.person_outline_outlined),
                    selectedIcon: Icon(Icons.person),
                    label: Text('Profile'),
                  ),
                ],
              ),
            ),
            // Screen Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: _screens[_selectedIndex],
              ),
            ),
          ],
        ),
      );
    } else {
      // Mobile / Tablet layout
      return Scaffold(
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 150),
          child: _screens[_selectedIndex],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outline,
                width: 1,
              ),
            ),
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedIndex,
            onTap: _onDestinationSelected,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                activeIcon: Icon(Icons.dashboard),
                label: 'Dashboard',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book_outlined),
                activeIcon: Icon(Icons.menu_book),
                label: 'Learning',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.terminal_outlined),
                activeIcon: Icon(Icons.terminal),
                label: 'Terminal',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.psychology_outlined),
                activeIcon: Icon(Icons.psychology),
                label: 'AI Tutor',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.autorenew_outlined),
                activeIcon: Icon(Icons.autorenew),
                label: 'Review',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_outlined),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      );
    }
  }
}
