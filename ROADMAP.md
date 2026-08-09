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
- [x] Develop simple local database structure for progress persistence (mock in-memory repository implementation)

### 📚 Phase 2: Curriculum Integration & Core Learning Engine (Milestone 2) [IN PROGRESS]
- [ ] Implement Curriculum Database with Level 01 Content (Linux Fundamentals)
- [ ] Create Lesson Renderer supporting concepts, examples, commands, and quick-checks
- [ ] Develop Question Engine supporting:
  - Multiple choice
  - True/False
  - Command building / ordering
- [ ] Implement Mastery & XP evaluation services
- [ ] Enable local persistence for Lesson Progress and XP

### 🔄 Phase 3: Spaced Repetition & Daily Plan (Milestone 3)
- [ ] Develop Spaced Repetition Service (Leitner or SuperMemo-2 baseline)
- [ ] Create Daily Plan Generator (personalized daily tasks)
- [ ] Implement Review Mode screen
- [ ] Add Weekly Streaks & Daily Goals tracker

### 👤 Phase 4: User Profile, Gamification & Settings (Milestone 4)
- [ ] Build User Profile and Learning Statistics dashboard
- [ ] Implement Achievements system (badges, milestones)
- [ ] Add Dark/Light mode theme toggle & font-size scaling controls
- [ ] Implement Data Backup (JSON Export / Import)

### 🖥️ Phase 5: Interactive Terminal Simulator (Milestone 5)
- [ ] Build virtual, client-side Linux Filesystem in Dart
- [ ] Create terminal shell input & interactive console widget
- [ ] Implement support for basic CLI commands (`pwd`, `ls`, `cd`, `mkdir`, `touch`, `rm`, `cat`)
- [ ] Connect lessons to terminal practice exercises

### 🤖 Phase 6: AI Tutor Integration (Milestone 6)
- [ ] Create Optional AI Tutor Interface (using Gemini API/MCP or secure endpoint)
- [ ] Implement contextual tutoring actions (Explain, Hint, Analyze My Command)
- [ ] Secure API key management (stored locally and securely)
- [ ] Optimize token usage by caching common responses and limiting context payloads

### 🧪 Phase 7: Advanced Labs & Full Curriculum (Milestone 7)
- [ ] Expand curriculum to Level 20 (Web Servers, Docker, Security, AWS)
- [ ] Implement Lab architecture supporting complex troubleshooting scenarios
- [ ] Design Docker-based local lab connections (optional desktop capability)

### 🎨 Phase 8: Final Polish, Optimization & Release (Milestone 8)
- [ ] Accessibility review (contrast, screen readers, keyboard navigation)
- [ ] Performance optimization (lazy list loading, database query optimization)
- [ ] Multi-platform distribution setup (Windows Installer, Web Deployment, Android APK)
