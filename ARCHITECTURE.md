# Architecture - Ubuntu Smart Tutor

This document describes the architectural patterns, folder structure, and software engineering decisions behind the **Ubuntu Smart Tutor** codebase.

---

## 🏗️ Architectural Overview
We follow a **Clean Architecture** style organized in a **feature-first** layout. This ensures that the application is:
1. **Maintainable**: Independent features can be modified without breaking unrelated code.
2. **Testable**: Business logic is separated from the UI widgets, allowing for robust unit and widget testing.
3. **Offline-First**: Repositories abstract where data comes from (local database vs future cloud sync), allowing the app to operate offline out of the box.

```text
       ┌────────────────────────────────────────────────────────┐
       │                       Presentation                     │
       │  - UI Widgets (Material 3)                             │
       │  - Controllers / State Notifiers (ChangeNotifier)     │
       └───────────────────────────┬────────────────────────────┘
                                   │
                                   ▼
       ┌────────────────────────────────────────────────────────┐
       │                        Domain                          │
       │  - Domain Models (Entities: Course, Lesson, Question)  │
       │  - Use Cases & Business Logic Rules                    │
       └───────────────────────────┬────────────────────────────┘
                                   │
                                   ▼
       ┌────────────────────────────────────────────────────────┐
       │                         Data                           │
       │  - Repository Implementations (Contract realization)  │
       │  - Data Sources (SQLite, Local Storage, JSON assets)   │
       └────────────────────────────────────────────────────────┘
```

---

## 📂 Folder Structure
The workspace directory is organized as follows:

```text
lib/
├── core/
│   ├── theme/          # Ubuntu brand styles, typography, and light/dark modes
│   ├── routing/        # App navigation and route generation
│   ├── constants/      # Static files, assets paths, and hardcoded values
│   ├── utilities/      # General helper functions (formatters, calculations)
│   └── errors/         # Custom exceptions and failures definitions
│
├── domain/             # Enterprise business entities
│   ├── models/         # Lesson, User, XP, Streak, Question, Attempt
│   └── repositories/   # Interfaces (contracts) defining database operations
│
├── data/               # Data layer implementation
│   ├── repositories/   # Implementations of domain repository contracts
│   ├── local/          # Database setup (SQLite / Path provider)
│   └── assets/         # Bundled static curriculum files (JSON representation)
│
├── services/           # Application-wide domain services (pure logic)
│   ├── learning/       # Calculations for course progress
│   ├── progress/       # User leveling and milestones
│   ├── mastery/        # Mastery percentage calculations by concept
│   ├── streak/         # Daily streak verification
│   ├── review/         # Spaced repetition scheduling
│   └── tutor/          # AI Tutoring orchestrator
│
├── features/           # Feature-specific UI, controllers, and pages
│   ├── home/           # Dashboard, daily goals, overview
│   ├── learning/       # Course explorer, modules, levels
│   ├── lessons/        # Lesson interactive page
│   ├── review/         # Review cards screen
│   ├── profile/        # Statistics, preferences, reset data
│   └── tutor/          # AI Tutor interactive chat interface
│
└── main.dart           # Application bootstrap and DI container setup
```

---

## 🔄 State Management
We use Flutter's built-in `ChangeNotifier` coupled with `ListenableBuilder` or simple dependency injection (like `InheritedWidget` or lightweight Service Locator packages like `get_it` or basic constructor passing) to manage state.

- **Why**: Keeps the project simple and highly readable for a student learning Flutter. Avoids importing complex and opinionated libraries (like Bloc or Riverpod) until the project size or architectural need warrants it.
- **Data Flow**: Unidirectional. UI triggers methods on a Controller (which extends `ChangeNotifier`). The Controller interacts with services/repositories, updates its internal state, and calls `notifyListeners()`. The UI rebuilds reactively.
