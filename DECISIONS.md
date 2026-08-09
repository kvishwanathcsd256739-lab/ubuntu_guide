# Architectural Decisions - Ubuntu Smart Tutor

This document records the design and architectural choices made during the development of Ubuntu Smart Tutor, along with their context and rationale.

---

## 🏛️ Decisions Log

### [AD-001] Folder Structure & Clean Architecture
* **Date**: August 10, 2026
* **Status**: **Approved** by Student
* **Context**: We need an architecture that supports both scaling the application and helping a student learn Flutter in a structured way.
* **Option A**: Flat structure (putting all files in `lib/` or `lib/widgets`). Simple, but doesn't scale.
* **Option B**: Pure Clean Architecture (layered: presentation, domain, data). Highly separated, but can feel overly verbose.
* **Option C**: Feature-First with Layer Separation. We organize by features (home, profile, lessons) and separate UI from domain entities and database models.
* **Decision**: **Option C (Feature-First with Layer Separation)**. Approved for scalability and learning.

---

### [AD-002] State Management Selection
* **Date**: August 10, 2026
* **Status**: **Approved** by Student
* **Context**: We need a way to manage and propagate state (such as XP, user streak, current lesson progress) throughout the widget tree.
* **Option A**: `setState()` only. Too simple; doesn't scale across multiple pages.
* **Option B**: Modern libraries (Riverpod / BLoC). Excellent for complex production apps, but steep learning curve for a beginner.
* **Option C**: `ChangeNotifier` + `ListenableBuilder` (using simple Dependency Injection). Clean, native to Flutter, very readable, and easily teaches the concept of reactive UI.
* **Decision**: **Option C**. Approved for initial implementation to keep learning overhead low.

---

### [AD-003] Design System & Visual Aesthetic
* **Date**: August 10, 2026
* **Status**: **Approved** by Student
* **Context**: Choosing the visual personality of the application.
* **Requirements**:
  - Keep the Ubuntu brand palette (aubergine, warm gray, orange).
  - Avoid glowing neon lights, heavy gradients, or excessive emojis.
  - Implement a developer-centric, clean design inspired by websites like `motion-primitives`, `Manus AI`, `shadcn/ui`, `Linear`, and `Vercel` (flat matte surfaces, crisp borders, refined layout, transparent execution/thinking steps, micro-interactions).
* **Decision**: **Ubuntu Matte Developer Style**. Emphasize structure, clear typography, and subtle transitions rather than gamified clutter.
