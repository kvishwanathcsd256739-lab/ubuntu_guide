# Project State - Ubuntu Smart Tutor

## Overview
**Ubuntu Smart Tutor** is an interactive desktop/web/mobile application built using Flutter to help beginners learn Ubuntu Linux, shell scripting, system administration, and deployment through a structured curriculum, spaced repetition, terminal simulations, and AI tutoring.

---

## Current Status

* **Current Milestone**: Milestone 2: Curriculum Integration & Offline Persistence (Complete!)
* **Current Phase**: Phase 2: Learning Engine Integration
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
- [x] Add dynamic level-unlocking system (completing all lessons in a level unlocks the next level)
- [x] Feed complete curriculum structure for Levels 01 to 05:
  - **Level 1: Linux Fundamentals** (Kernel, GNU/Linux, Ubuntu Server/Desktop, Server Dominance)
  - **Level 2: Terminal Fundamentals** (Opening terminal, prompt vars, cd, ls, pwd, arguments, flags)
  - **Level 3: Linux Filesystem** (Unified Root /, FHS, /etc configuration folder, /bin user executable folder, /home workspaces)
  - **Level 4: Files & Directories** (touch, mkdir, cp, mv, rm CRUD actions, cat, less, head, tail view utilities)
  - **Level 5: Permissions** (rwx permissions, user/group/others, chmod symbolic modifiers, numeric 755/644 calculations)
- [x] Formulate quiz questions testing comprehension (multiple-choice and true/false) for all Levels 1-5
- [x] Integrate mock testing in `widget_test.dart` to verify persistent loading layers

### 🔄 Phase 3: Spaced Repetition & Daily Plan (Milestone 3 - Next)
- [ ] Develop Spaced Repetition Service (Leitner or SuperMemo-2 scheduling model)
- [ ] Create Daily Plan Generator (creating dynamic learning/review pipelines)
- [ ] Implement Review Mode screen (rendering active-recall question cards)
- [ ] Add Streaks & Daily Goals checking systems

---

## Completed Milestones
* **Milestone 1 — App Shell & Foundation**: App structures, adaptive shells, custom dark themes, mock repositories, and test suits.
* **Milestone 2 — Curriculum & Persistence**: Full Levels 1-5 curriculum lessons and database question integrations, persistent user save states, and level unlock workflows.

---

## Known Bugs & Issues
* None. All tests are passing cleanly and the app builds smoothly.

---

## Next Recommended Tasks
1. **Interactive Review**: Review how the database holds state after completing Lesson 1 & Lesson 2 and scoring quiz questions.
2. **Review Screen Setup (Milestone 3)**: Replace the Spaced Repetition static placeholder screen with an active recall system.
