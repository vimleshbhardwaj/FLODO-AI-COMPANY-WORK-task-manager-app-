# Task Manager App

A production-quality task management Flutter application built as a Take-Home Assignment.

## Features & Choices

*   **Track Chosen:** Track B (Mobile Specialist) with local SQLite persistence.
*   **Stretch Goal Implemented:** Debounced Autocomplete Search (300ms) with RichText substring highlighting.
*   **Architecture:** Feature-first structure using `flutter_riverpod` for precise reactive state management.
*   **Database:** `sqflite` with SQLite transactions and `LEFT JOIN` queries natively, plus a seamless smart in-memory fallback for testing UI instantly on the Web/Chrome.
*   **UI/UX Aesthetic:** High-bar visual polish utilizing Google Fonts (Inter), custom Slide/Fade page transitions, swipe-to-delete contextual actions, skeleton loading screens, intuitive blank states, and interactive drag-and-drop handles.
*   **Draft Persistence:** Automatic background syncing to `shared_preferences` that restores user input instantly on app startup and clears on save.

## Prerequisites

1.  Flutter SDK (`>=3.3.0 <4.0.0`)
2.  An IDE (Android Studio, VS Code, or IntelliJ) with Flutter plugins installed.
3.  Target Simulator/Emulator (iOS/Android) or Desktop environment.

## Setup Instructions

1.  **Generate Platform Folders**: Since the dart business logic was scaffolded cleanly, ensure your CLI creates the necessary native wrapping folders (Android/iOS) first:
    ```bash
    cd task_manager_app
    flutter create .
    ```
2.  **Fetch Dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Run the Application**:
    ```bash
    # To run on native Mobile/Desktop
    flutter run

    # To run instantly in your Browser
    flutter run -d chrome
    ```

## App Modules

*   **`task_provider.dart`**: Core `StateNotifier` wrapping SQLite. Implements optimistic UI rendering for lag-free drag-and-drop sorting.
*   **`draft_provider.dart`**: Syncs and auto-restores unsubmitted form inputs via `SharedPreferences`.
*   **`search_provider.dart` & `filter_provider.dart`**: Maps string comparisons and status enums to efficiently slice the task array natively. 
*   **`database_helper.dart`**: Singleton for data integrity managing raw SQLite `JOIN` transactions for blocked task status checks.
*   **`highlighted_text.dart`**: Performance-conscious utility widget parsing and dynamically coloring matched Substrings natively.

## AI Usage Notes

This codebase was intentionally authored collaboratively with generative AI. AI was leveraged for:
- Implementing Riverpod and efficiently wiring `ConsumerStatefulWidget` async mechanisms.
- Database SQL configurations and syntax generation for self-referencing relationship mapping.
- Boilerplate generation and scaffolding repetitive Flutter components.
- Advanced Custom Transition (`SlideFadePageRoute`) tuning.
