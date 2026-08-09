# Learning Log - Ubuntu Smart Tutor

This log tracks the concepts, features, and lessons that the student has learned while building this application.

---

## 🎯 Current Level: Upper-Intermediate (Milestone 3 Complete!)
* **Focus**: Spaced repetition, active-recall loops, Leitner scheduling algorithms, and dynamic system queues.

---

## 📚 Flutter & Dart Concepts Learned

### 🧱 Widgets & UI
- [x] **StatelessWidget & StatefulWidget**: Core widget structures.
- [x] **Navigation & Page Routes**: Transitions between pages, lessons, and interactive quiz sheets.
- [x] **Adaptive Navigation**: Displaying NavigationRail (sidebar) for desktop/web and BottomNavigationBar for mobile.
- [x] **ValueListenableBuilder**: Toggling light/dark theme modes reactively.

### 🌐 Data & State
- [x] **shared_preferences Integration**: Storing persistent settings and serialized JSON strings (StudentProgress) locally.
- [x] **JSON Serialization**: Writing `toJson()` and `fromJson()` mappings in Dart to encode complex objects.
- [x] **ChangeNotifier / ListenableBuilder**: Notifying and reactively redrawing UI pages when completing actions.
- [x] **Leitner Box Spaced Repetition**: Designing a custom service that calculates review schedules based on correctness, sorting items into Box 1 (1 day), Box 2 (3 days), Box 3 (7 days), Box 4 (14 days), and Box 5 (30 days).
- [x] **Dynamic Agendas**: Writing business algorithms to parse user progress and dynamically suggestions study priorities.

---

## 🐧 Linux Concepts Covered
*All Level 01 to Level 05 concepts are active in the application database (Bootloader, kernel space vs user space, CLI navigation, Unified tree directories, permissions chmod math, etc.) and connected to the review queues.*

---

## 🛠️ Challenges & Problems Solved
- **MissingPluginException in Widget Tests**: Initialized mock shared preferences in the test runner.
- **Dynamic Task Lists**: Wrote search filters that parse lesson completeness to locate and suggest the next incomplete item on the home page dynamically.
