# Project State - Ubuntu Smart Tutor

## Overview
**Ubuntu Smart Tutor** is an interactive desktop/web/mobile application built using Flutter to help beginners learn Ubuntu Linux, shell scripting, system administration, and deployment through a structured curriculum, spaced repetition, terminal simulations, and AI tutoring.

---

## Current Status

* **Current Milestone**: Milestone 5: Interactive Terminal Simulator (Complete!)
* **Current Phase**: Phase 5: Terminal Simulator Integration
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

### 🤖 Phase 6: AI Tutor Integration (Milestone 6 - Next)
- [ ] Create Optional AI Tutor Interface (using Gemini API/MCP or secure endpoint)
- [ ] Implement contextual tutoring actions (Explain, Hint, Analyze My Command)
- [ ] Secure API key management (stored locally and securely)
- [ ] Optimize token usage by caching common responses and limiting context payloads

---

## Completed Milestones
* **Milestone 1 — App Shell & Foundation**: App structures, adaptive layouts, brand themes, navigation patterns, and test suites.
* **Milestone 2 — Curriculum & Persistence**: Levels 1-5 lesson curriculum datasets, persistent user saving, and dynamic level unlocking.
* **Milestone 3 — Spaced Repetition Engine**: Leitner box scheduling services, dynamic daily home agendas, active-recall card deck interfaces, and progress save systems.
* **Milestone 4 — Profile & Settings**: Student statistic grids, dynamic achievements tracking, theme controllers, and Base64 offline backup/import keys.
* **Milestone 5 — Terminal Simulator**: Fully functional client-side mock Linux terminal executing file CRUD, permission alterations, history searches, and directory navigation in pure Dart VFS.

---

## Known Bugs & Issues
* None. All tests are passing cleanly and the app builds smoothly.

---

## Next Recommended Tasks
1. **Develop Phase 6: AI Tutor**: Define layout components for the AI Chat assistant, add API connection wrappers, and handle storage values for keys settings.
