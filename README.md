
# Todo Flutter App

A small, elegant Todo List app built with **Flutter**, **Riverpod** for state management, and **Hive** for local persistence.

## ✨ Highlights
- Material 3 UI with responsive layout
- Two screens: Home and Add Todo
- Add, toggle, delete todos
- Local persistence via Hive (no internet required after `pub get`)
- Riverpod `StateNotifier` for clean separation of concerns
- Simple animations (FAB → Add screen Hero, checkbox scale transition)
- Filter menu (All / Completed / Pending)
- One widget test

## 🧱 Project Structure
```
lib/
  data/todo_repository.dart        # Persistence boundary (Hive)
  models/todo.dart                 # Todo model + Hive adapter
  state/todo_controller.dart       # Riverpod StateNotifier (business logic)
  ui/
    home_screen.dart               # List + filters + FAB
    add_todo_screen.dart           # Form with validation
    widgets/todo_item.dart         # Reusable list tile with dismiss-to-delete
```

## 🚀 Run
1. Ensure Flutter SDK is installed.
2. From the project root:
   ```bash
   flutter pub get
   flutter run
   ```

## 🧪 Test
```bash
flutter test
```

## 🧠 Design Choices
- **Riverpod**: lightweight, testable, predictable.
- **Hive**: ultra-fast key-value storage with minimal boilerplate. Manual TypeAdapter to avoid build_runner.
- **Separation**: model → repository → controller → UI to keep responsibilities clear.
- **Null safety**: non-nullable fields for model; form validates input.
- **Async**: `await` for init and repo calls to ensure write ordering.

## ⚠️ Known Limitations
- No multi-list / projects support (kept intentionally simple).
- Basic filtering only (no full-text search index).
- No cloud sync.

## 📄 License
MIT

### New UI bits
- Dark, card-based design with drawer section (All/Home/Work/School)
- Optional group selection on Add screen

- Live search on text change, swipe right to toggle, swipe left to delete, and staggered list animations.
# todo_app
