# 🌙 Somnia - Smart Sleep Tracker

**Somnia** is a privacy-focused, offline-first mobile application designed to help students and professionals regain control of their sleep discipline. Built with Flutter, Somnia goes beyond simple logging by implementing a **Wake Verification System** that requires a physical action (selfie) to ensure the user is genuinely awake.

---

## 🚀 Key Features

- **Automated Sleep Tracking**: Real-time duration calculation using reactive state management.
- **Wake-Up Verification**: Integrated camera module requiring a selfie to end the tracking session, preventing "snoozing" or accidental deactivation.
- **Offline-First Architecture**: 100% local storage. Your data never leaves your device—no internet, no cloud, total privacy.
- **Crash Recovery (Anti-Data Loss)**: Intelligent session monitoring that restores pending tracking sessions even if the device restarts or the app is closed unexpectedly.
- **Sleep Quality Analytics**: Chronological history with visual labels and photographic proof of your morning routine.

---

## 🛠️ Technical Stack

- **Framework**: [Flutter](https://flutter.dev/) (v3.x+)
- **Language**: [Dart](https://dart.dev/)
- **State Management**: [Provider](https://pub.dev/packages/provider) (ChangeNotifier pattern)
- **Local Database**: [Hive NoSQL](https://docs.hivedb.dev/) (High-performance key-value store)
- **Hardware Integration**: [image_picker](https://pub.dev/packages/image_picker) for native camera access.

---

## 🏗️ Architecture & Logic

Somnia follows the **Separation of Concerns (SoC)** principle to ensure the codebase is modular, maintainable, and scalable:

1. **Presentation Layer (UI)**: Built with Material 3, focusing on a "Dark Mode Standard" for eye comfort during night usage.
2. **Business Logic Layer (Provider)**: Managed by `SleepProvider`, which handles all time calculations and state transitions.
3. **Data Layer (Model & Hive)**: Uses `SleepLog` models to handle serialization (`toMap`) and deserialization (`fromMap`) for persistent storage in **Dual-Box Hive** (Settings & Logs).

---

## 📁 Project Structure

```text
lib/
├── models/       # Data schemas and serialization logic
├── provider/     # Business logic and state management
├── screens/      # UI Layer (Home, Track, History, Profile)
├── widgets/      # Reusable UI components
└── main.dart     # Entry point and global configuration
