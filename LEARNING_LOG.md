# Learning Log - Ubuntu Smart Tutor

This log tracks the concepts, features, and lessons that the student has learned while building this application.

---

## 🎯 Current Level: Intermediate (Milestone 2 Complete!)
* **Focus**: Persistent local storage, JSON serialization, dynamic level unlocks, and Levels 01 to 05 curriculum.

---

## 📚 Flutter & Dart Concepts Learned

### 🧱 Widgets & UI
- [x] **StatelessWidget & StatefulWidget**: Core widget construction patterns.
- [x] **Navigation & Page Routes**: Transitioning between the learning path, lessons, and interactive quiz sheets.
- [x] **Adaptive Navigation**: Displaying NavigationRail (sidebar) for desktop/web and BottomNavigationBar for mobile.
- [x] **ValueListenableBuilder**: Rebuilding specific layouts when the ThemeManager toggles Light/Dark Mode.

### 🌐 Data & State
- [x] **shared_preferences Integration**: Storing persistent data key-value pairs (XP, streaks) and serialized JSON strings (StudentProgress) locally.
- [x] **JSON Serialization**: Writing `toJson()` and `fromJson()` mappings in Dart to encode complex objects into flat strings.
- [x] **ChangeNotifier / ListenableBuilder**: Notifying and reactively redrawing UI pages when completing actions.
- [x] **Dynamic Progression Rules**: Programmatic checking of module levels to unlock subsequent items.

---

## 🐧 Linux Concepts Covered

### 📁 Level 01 — Linux Fundamentals
* Linux kernel duties (CPU, RAM, device interface).
* Open source distribution packages (Debian vs Ubuntu).
* Server CLI advantages vs personal GUI interfaces.

### 🐚 Level 02 — Terminal Fundamentals
* Structure of prompts (`student@ubuntu:~$ `).
* Command line anatomy (`command [flags] [arguments]`).
* Basic tools: `pwd`, `ls`, and `cd`.

### 🌳 Level 03 — Linux Filesystem
* Unified root directory (`/`).
* FHS standard directories: `/etc` (config), `/bin` (executables), and `/home` (workspaces).

### 📝 Level 04 — Files & Directories
* File operations: `touch` (create), `mkdir` (folder), `cp` (copy), `mv` (rename/move), `rm` (delete).
* Reading file data: `cat` (all), `less` (scrollable), `head` (first lines), and `tail` (last lines / logging stream).

### 🔑 Level 05 — Permissions
* Three scopes: User, Group, and Others (u, g, o).
* Permission flags: Read, Write, and Execute (r, w, x).
* Modify permissions: Symbolic commands (`chmod u+x`) and numeric octal calculations (e.g. `755` = `rwxr-xr-x`, `644` = `rw-r--r--`).

---

## 🛠️ Challenges & Problems Solved
* **MissingPluginException in Widget Tests**: Configured `SharedPreferences.setMockInitialValues({});` before building widget trees in `widget_test.dart` to prevent platform channel failures during automated QA testing.
* **Escaping Prompt Syntax**: Solved compilation errors caused by Dart string interpolation reading command prompts by escaping `$` symbols inside multi-line strings (`\$`).
