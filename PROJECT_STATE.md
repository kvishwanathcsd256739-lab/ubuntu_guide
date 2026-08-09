# Project State - Ubuntu Smart Tutor

## Overview
**Ubuntu Smart Tutor** is an interactive desktop/web/mobile application built using Flutter to help beginners learn Ubuntu Linux, shell scripting, system administration, and deployment through a structured curriculum, spaced repetition, terminal simulations, and AI tutoring.

---

## Current Status

* **Current Milestone**: Milestone 1: App Foundation & Core Learning Engine (Complete!)
* **Current Phase**: Phase 1: Setup and Architecture
* **Last Updated**: August 10, 2026

---

## Active Tasks & Progress

### 🧱 Phase 1: Foundation & Infrastructure (Completed!)
- [x] Initial environment setup and verification (`flutter doctor`, `devices` checked)
- [x] Git repository initialization
- [x] Directory and folder structure setup (Clean Architecture, Feature-first)
- [x] Theme configuration (Ubuntu Dark/Light Developer-Focused Matte Theme)
- [x] Adaptive Navigation shell (NavigationRail for desktop/web, BottomNavigationBar for mobile)
- [x] Dashboard Screen UI (streaks, XP, core course card, daily agenda, mastery level progress list)
- [x] Learning Path Screen UI (Levels list, Module bullet list, and clickable Lesson cards)
- [x] Core domain models defined (`LinuxLevel`, `LinuxModule`, `Lesson`, `LessonSection`, `Question`, `StudentProgress`)
- [x] In-memory database & repository interface setup (`LearningRepository` and `LearningRepositoryImpl`)
- [x] Lesson Screen UI (rendering markdown-like sections, monospaced terminal code blocks with clipboard copy, tips/warning callout blocks, and quiz path validation)
- [x] Question Screen UI (interactive multiple-choice and true-false quizzes, check-answers, detailed explanation panels, progress bar, and score results dialogs)
- [x] Profile Screen UI (user stats, dynamic light/dark theme switch, and danger zone progress-reset dialogs)
- [x] Review Screen UI (spaced repetition placeholder layout and explanation panel)
- [x] Automated QA unit tests compiled and passed (`widget_test.dart` passes)

### 📚 Phase 2: Curriculum Integration & Spaced Repetition (Milestone 2 - Next)
- [ ] Research/Integrate formal local database (SQLite/sqflite or Object DB like Hive/Isar)
- [ ] Feed curriculum levels 01 to 05 into DB assets
- [ ] Build basic daily review engine calculations

---

## Completed Milestones
* **Milestone 1 — App Shell & Foundation**: Established project core layers, layouts, brand themes, navigation patterns, mock repo datasets, quiz structures, and visual screens. Tested and compiles 100% green.

---

## Known Bugs & Issues
* None. All tests are passing and compilation is warnings-free.

---

## Next Recommended Tasks
1. **Present Milestone 1 for Visual Verification**: The student can launch the application (Chrome web or Windows desktop) and click through the Home, Learning Path, Lesson, Quiz, Profile theme switcher, and Reset settings.
2. **Architecture Decision for Database**: Discuss adding the SQLite (`sqflite`) package or `hive` for persistent offline-first progress storage.
3. **Build curriculum content**: Import Levels 2, 3, 4, 5 into JSON files to load into database assets.
