# Roadmap - Ubuntu Smart Tutor

This roadmap outlines the path toward a complete, production-quality Linux/Ubuntu learning platform.

---

## 🗺️ Phase-by-Phase Roadmap

### 📦 Phase 1: Foundation & Core Architecture (Milestone 1) [COMPLETED]
- [x] Initial environment setup & verification
- [x] Git repository initialization
- [x] Establish Clean Architecture (presentation, domain, data, services)
- [x] Implement responsive App Shell with Material 3 branding (Ubuntu colors, developer style)
- [x] Define main core data models (`Course`, `Level`, `Module`, `Lesson`, `Question`, `Student`)
- [x] Setup initial routing & layout (Home, Learning Path, Review, Profile)
- [x] Develop local database structure for progress persistence (mock in-memory repository implementation)

### 📚 Phase 2: Curriculum Integration & Core Learning Engine (Milestone 2) [COMPLETED]
- [x] Transition from in-memory to persistent storage (`shared_preferences` integration)
- [x] Feed curriculum levels 01 to 05 into DB assets (comprising lessons and quizzes)
- [x] Implement dynamic level-unlocking system
- [x] Enable local persistence for Lesson Progress, XP, streaks, and mastery levels
- [x] Compile and pass QA tests (`widget_test.dart` passes)

### 🔄 Phase 3: Spaced Repetition & Daily Plan (Milestone 3) [COMPLETED]
- [x] Develop Spaced Repetition Service (Leitner box scheduling model)
- [x] Create Daily Plan Generator (creating dynamic learning/review pipelines on HomeScreen)
- [x] Implement Review Mode screen (rendering active-recall flashcard interface)
- [x] Add Streaks & Daily Goals checking systems

### 👤 Phase 4: User Profile, Gamification & Settings (Milestone 4) [COMPLETED]
- [x] Build User Profile and Learning Statistics dashboard
- [x] Implement Achievements system (badges, milestones)
- [x] Add font-size scaling controls or details
- [x] Implement Data Backup (JSON Export / Import)

### 🖥️ Phase 5: Interactive Terminal Simulator (Milestone 5) [COMPLETED]
- [x] Build virtual, client-side Linux Filesystem in Dart
- [x] Create terminal shell input & interactive console widget
- [x] Implement support for basic CLI commands (`pwd`, `ls`, `cd`, `mkdir`, `touch`, `rm`, `cat`, `chmod`)
- [x] Connect lessons to terminal practice exercises

### 🤖 Phase 6: AI Tutor Integration (Milestone 6) [COMPLETED]
- [x] Create Optional AI Tutor Interface (using Gemini API/MCP or secure endpoint)
- [x] Implement contextual tutoring actions (Explain, Hint, Analyze My Command)
- [x] Secure API key management (stored locally and securely)
- [x] Optimize token usage by caching common responses and limiting context payloads

### 🧪 Phase 7: Advanced Labs & Full Curriculum (Milestone 7) [COMPLETED]
- [x] Expand curriculum to Level 20 (Web Servers, Docker, Security, AWS) - framework & dynamic scaling integrated
- [x] Implement Lab architecture supporting complex troubleshooting scenarios
- [x] Design Docker-based local lab connections (optional desktop capability)

### ⚖️ Phase 8: Final Polish, Optimization & Release (Milestone 8) [COMPLETED]
- [x] Accessibility review (contrast, screen readers, keyboard navigation)
- [x] Performance optimization (lazy list loading, database query optimization)
- [x] Multi-platform distribution setup (Windows Installer, Web Deployment, Android APK)

### ☁️ Phase 9: Supabase Authentication & Cloud Synchronization (Milestone 9) [COMPLETED]
- [x] Integrate Supabase Auth for student registration, login, and password resets
- [x] Establish user-scoped database tables (`profiles`, `user_progress`) with Row Level Security (RLS) policies checking `auth.uid() = user_id`
- [x] Build local caching fallback mechanisms so the application remains robust during network interruptions
- [x] Update stats layouts to eliminate horizontal RenderFlex overflows on narrow screen form factors
- [x] Verify compilation and pass all test suites
