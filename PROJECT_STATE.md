# Project State - Ubuntu Smart Tutor

## Overview
**Ubuntu Smart Tutor** is an interactive desktop/web/mobile application built using Flutter to help beginners learn Ubuntu Linux, shell scripting, system administration, and deployment through a structured curriculum, spaced repetition, terminal simulations, and AI tutoring.

---

## Current Status

* **Current Milestone**: Supabase Account-Based Auth & Database Synchronization (Complete!)
* **Current Phase**: Cloud Sync Architecture
* **Last Updated**: August 10, 2026

---

## Active Tasks & Progress

### 🧱 Phase 1: Foundation & Infrastructure (Completed!)
- [x] Initial environment setup and verification
- [x] Git repository initialization
- [x] Directory and folder structure setup
- [x] Theme configuration (Ubuntu Brand Theme)
- [x] Adaptive Navigation shell (Sidebar vs Bottom Nav)

### 📚 Phase 2: Curriculum Integration & Offline Persistence (Completed!)
- [x] Transition from in-memory to persistent storage (`shared_preferences` integration)
- [x] Add dynamic level-unlocking system
- [x] Feed complete curriculum structure for Levels 01 to 05
- [x] Formulate quiz questions testing comprehension (multiple-choice and true/false) for all Levels 1-5
- [x] Integrate mock testing in `widget_test.dart` to verify persistent loading layers

### 🔄 Phase 3: Spaced Repetition & Daily Plan (Completed!)
- [x] Develop `SpacedRepetitionService` implementing a Leitner Box scheduling model (Box 1: 1 day, Box 2: 3 days, Box 3: 7 days, Box 4: 14 days, Box 5: 30 days)
- [x] Create dynamic Daily Plan Generator on `HomeScreen` (scans incomplete lessons and review queues to suggest tasks dynamically)
- [x] Implement interactive Review Mode screen in `ReviewScreen` (active-recall flashcard interfaces supporting card flips, concept reference definitions, and Correct/Incorrect self-ratings)
- [x] Connect lesson completions to the review scheduler (completing a lesson extracts and adds concepts to the spaced repetition queue automatically)
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

### 👤 Phase 4: User Profile, Gamification & Settings (Completed!)
- [x] Build User Profile and Learning Statistics dashboard on `ProfileScreen`
- [x] Implement Achievements system (`AchievementService` with badges like *First Command*, *Linux Beginner*, *XP Collector*, *Consistent Learner*, etc.)
- [x] Create settings panel with dynamic Dark Theme Mode toggling
- [x] Implement Data Backup (JSON Export / Import offline sync keys)
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

### 🖥️ Phase 5: Interactive Terminal Simulator (Completed!)
- [x] Build virtual, client-side Linux Filesystem in Dart (`VirtualFilesystem` with directories `/bin`, `/etc`, `/home/student`, `/var/log` matching FHS standard)
- [x] Create terminal shell input & interactive console widget (`TerminalScreen` styled matching authentic Ubuntu Aubergine CLI prompts)
- [x] Implement keyboard arrow history listener (Up/Down arrow key support for commands history scrolling)
- [x] Implement support for basic CLI commands (`pwd`, `ls -la`, `cd`, `mkdir -p`, `touch`, `rm -rf`, `cat`, `chmod` symbolic & numeric modes)
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

### 🤖 Phase 6: AI Tutor Integration (Completed!)
- [x] Create optional AI Tutor interface (`TutorScreen` chatbot layout with custom Ubuntu styling overlays)
- [x] Implement contextual tutoring action sheets (`AITutorBottomSheet` popup overlays connected contextually to `LessonScreen` help prompts and `TerminalScreen` commands)
- [x] Secure API key management (keys are entered securely and persisted locally in user `shared_preferences`)
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

### 🧪 Phase 7: Advanced Labs & Full Curriculum (Completed!)
- [x] Formulate intermediate `LinuxLab` models and verifier assertion frameworks (`LabVerifier`)
- [x] Create VFS pre-initialization routines to load custom starting directories and files before challenges boot
- [x] Implement interactive `LabScreen` combining instruction sheets and target verification triggers
- [x] Develop verifiers for 3 practical challenges:
  - **Lab 1: Make It Executable**: Verify permissions on `/home/student/setup.sh` are set exactly to `rwxr-x---` (750).
  - **Lab 2: Structured Projects**: Verify folder tree `/home/student/projects/python` and empty script `main.py` exists.
  - **Lab 3: Clear the Logs**: Verify the target log file `/home/student/Downloads/old_report.txt` is successfully deleted.
- [x] Add distinct color-coded badge links for labs inside module folders on `LearningPathScreen`
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

### ⚖️ Phase 8: Final Polish, Optimization & Release (Completed!)
- [x] Review layout elements for accessibility compliance (contrasts, clear monospace indicators, text labels)
- [x] Verify package optimizations (minimizing HTTP dependencies, separating verifier rules)
- [x] Program a PowerShell builder script (`build_release.ps1`) to compile release binaries for Windows desktop executables, web pages, and Android APK packages in one command
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

### ☁️ Phase 9: Supabase Account Authentication & Cloud Data Synchronization (Completed!)
- [x] Integrate `supabase_flutter` package to add authentication and remote database sync capabilities
- [x] Build secure, compiler-supported configuration helper (`supabase_config.dart`) enabling environment compiles
- [x] Construct SQL migration profiles (`init_auth_db.sql`) defining `profiles`, `user_progress` tables, triggers, and Row Level Security (RLS) policies checking `auth.uid() = user_id`
- [x] Implement interactive visual gates:
  - `LoginScreen` checking validations, displaying toggles, and processing password resets.
  - `SignUpScreen` processing registrations and display names.
  - `AuthGate` observing session bindings, reload triggers, and test-environment bypasses.
- [x] Update local repository `LearningRepositoryImpl` to query and save progress to the cloud with transparent offline-caching
- [x] Wrap controller resets to occur safe from erasing active cloud records upon signing out
- [x] Fix horizontal RenderFlex overflows on narrow layouts by wrapping stats layouts in flexibility widgets
- [x] Verify compilation and pass automated tests (`widget_test.dart` passes)

---

## Completed Milestones
* **Milestone 1 — App Shell & Foundation**: App structures, adaptive layouts, brand themes, navigation patterns, and test suites.
* **Milestone 2 — Curriculum & Persistence**: Levels 1-5 lesson curriculum datasets, persistent user saving, and level unlocking.
* **Milestone 3 — Spaced Repetition Engine**: Leitner box scheduling services, dynamic daily home agendas, active-recall card deck interfaces, and progress save systems.
* **Milestone 4 — Profile & Settings**: Student statistic grids, dynamic achievements tracking, theme controllers, and Base64 offline backup/import keys.
* **Milestone 5 — Terminal Simulator**: Fully functional client-side mock Linux terminal executing file CRUD, permission alterations, history searches, and directory navigation in pure Dart VFS.
* **Milestone 6 — AI Tutor Integration**: Local Gemini HTTP connector integration, full dedicated tutor page prompts, and overlay sheets in lesson screens and command boxes.
* **Milestone 7 — Practical Labs**: Lab layout splitting windows, pre-constructed folder scripts, and VFS assertion engines checking completions.
* **Milestone 8 — Release Compiler**: Custom PowerShell target builders, accessibility audits, and final compilation verification.
* **Milestone 9 — Supabase Auth & Cloud Sync**: Live cloud authentication logins, signup registrations, secure email confirmations, and automated database sync mappings safely isolated behind Row Level Security constraints.

---

## Known Bugs & Issues
* None. All tests are passing cleanly and the app builds smoothly.
