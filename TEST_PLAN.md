# Test Plan - Ubuntu Smart Tutor

This document details the test scenarios, verification checklists, and QA procedures for ensuring application stability and visual correctness.

---

## 🧪 Quality Assurance Approach
We combine:
1. **Automated Tests**: Unit testing for business logic (Mastery, Spaced Repetition, XP/Streaks) and widget testing for key reusable controls.
2. **Manual Visual Verification**: Double-checking design layout, responsiveness, animations, and typography changes on target platforms.

---

## 📋 Verification Checklists

### 🧱 Milestone 1: App Shell & Foundation
- [ ] **Responsive Navigation Check**:
  - Desktop view displays `NavigationRail` / Sidebar.
  - Mobile view displays `BottomNavigationBar`.
  - Tablet view adapts cleanly.
- [ ] **M3 Theme Check**:
  - Theme colors reflect Ubuntu aubergine/orange brand identity.
  - Text scales correctly and is readable in both light and dark modes.
- [ ] **Main Screen Navigation**:
  - Tabbing between Home, Learning Path, Review, and Profile runs smoothly.

---

## 📝 Test Scenarios

### Scenario 1: Initial App Load (First Time User)
* **Goal**: Verify the user starts with empty progress, a 0-day streak, and the introduction module unlocked.
* **Steps**:
  1. Clear all local application data.
  2. Launch the app.
  3. Verify dashboard displays "0 XP" and a "0-day streak".
  4. Verify the learning path starts with Level 01 "Linux Fundamentals" unlocked.

### Scenario 2: Lesson Progression & XP Award
* **Goal**: Complete a lesson and verify XP increases, lesson is marked completed, and streak updates.
* **Steps**:
  1. Navigate to Level 01 -> Lesson 1 "What is Linux?".
  2. Complete the lesson content and answer the quick-check question correctly.
  3. Verify "Lesson Complete" screen shows XP awarded.
  4. Return to Dashboard and check XP count increased.
  5. Close and reopen the app; verify XP is preserved.
