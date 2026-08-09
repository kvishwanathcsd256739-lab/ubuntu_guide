# Learning Log - Ubuntu Smart Tutor

This log tracks the concepts, features, and lessons that the student has learned while building this application.

---

## 🎯 Current Level: Beginner (Foundation Complete!)
* **Focus**: Setting up the Flutter environment, project structure, adaptive layouts, Material 3 theming, and ChangeNotifier state management.

---

## 📚 Flutter & Dart Concepts Learned

### 🧱 Widgets & UI
- [x] **StatelessWidget**: Widgets that do not store state and only rebuild when their constructor parameters change. Used for stateless screens like `HomeScreen` and stat cards.
- [x] **StatefulWidget**: Widgets that maintain a mutable state block that can trigger a UI rebuild via `setState()`. Used for interactive screens like `LessonScreen` and `QuestionScreen`.
- [x] **Column & Row**: Layout widgets for vertical and horizontal alignment.
- [x] **Navigation & Page Routes**: Swapping pages programmatically and launching temporary screens via `Navigator.push`.
- [x] **Material 3 Theme**: Building customized light/dark color palettes and passing theme tokens down via `Theme.of(context)`.
- [x] **ValueListenableBuilder**: Reactively rebuilding specific parts of the widget tree when a simple value (like the app's `ThemeMode`) notifies changes.
- [x] **NavigationRail & BottomNavigationBar**: Creating responsive desktop side-drawers and mobile bottom bar navigation systems that switch layouts automatically based on screen width.

### 🌐 Data & State
- [x] **ChangeNotifier**: A class that can be extended to manage application state and notify observers when it changes. Used for our global `LearningController`.
- [x] **ListenableBuilder**: A modern widget that listens to a `Listenable` (like `ChangeNotifier`) and automatically rebuilds its children whenever the controller notifies changes. Used on `HomeScreen` and `ProfileScreen`.
- [x] **Repository Pattern**: Abstracting the source of data (in-memory vs database) behind a contract (`LearningRepository`), allowing the UI to remain unaffected by data source changes.

---

## 🐧 Linux Concepts Covered
- [x] **Linux Kernel**: Sits between hardware and applications; manages CPU, memory, and devices.
- [x] **User Space vs Kernel Space**: Memory protection system separating core OS processes from user programs.
- [x] **Distributions (Distros)**: Operating systems bundling the Linux kernel with utility tools (e.g., Ubuntu, Debian).
- [x] **Server vs Desktop**: Server has no GUI and interacts via CLI; desktop includes graphical environments like GNOME.

---

## 🛠️ Challenges & Problems Solved
- **Dart String Interpolation**: Discovered that a `$` symbol inside a regular single-quoted string represents a variable reference. Escaped it using `\$` to prevent compilation failures when displaying shell prompts (e.g. `student@ubuntu:~\$ `).
- **Theme Data Types**: Fixed the type mismatch by using `CardThemeData` and `DialogThemeData` (instead of the widget classes `CardTheme` and `DialogTheme`) in the MaterialApp's ThemeData.
