# Flutter Scaffolder

Run simple commands to build whole project structure.

`scaffolder.dart` is a Dart CLI generator script designed to bootstrap modular feature/resource folders in your Flutter project following a consistent architecture.

---

## 🚀 Quick Start

Place `scaffolder.dart` inside your project's `bin/` directory and execute it using `dart run`:

```bash
dart run bin/scaffolder.dart <resource_name> [options]
```

---

## 📖 Usage Examples

### 1. Default Generation (Stateless + `view` suffix)

```bash
dart run bin/scaffolder.dart user_profile
```

**Generated structure:**
```text
lib/app/resources/user_profile/
├── labels/
│   └── user_profile_view_labels.dart
├── models/
│   └── user_profile.dart
├── services/
├── views/
│   └── user_profile_view.dart (StatelessWidget)
└── widgets/
```

---

### 2. Custom Widget Suffix (e.g. `screen` or `page`)

Customize both the widget/label class names and the target folder (e.g., `screens` instead of `views`).

```bash
dart run bin/scaffolder.dart user_profile --widget-suffix=screen
```

**Generated structure:**
```text
lib/app/resources/user_profile/
├── labels/
│   └── user_profile_screen_labels.dart
├── models/
│   └── user_profile.dart
├── services/
├── screens/
│   └── user_profile_screen.dart (UserProfileScreen)
└── widgets/
```

---

### 3. Stateful Widget Generation

Pass `--widget-type=stateful` (or `--type=stateful`) to generate a `StatefulWidget` instead of the default `StatelessWidget`.

```bash
dart run bin/scaffolder.dart user_profile --widget-suffix=screen --widget-type=stateful
```

---

## ⚙️ Options & Flags

| Flag / Option | Description | Default |
| :--- | :--- | :--- |
| `<resource_name>` | **Required**. The resource/feature name in `snake_case` or `camelCase`. | — |
| `--widget-suffix=<name>` | Defines the suffix for the UI component and the corresponding folder name (e.g. `screen`, `page`, `view`). | `view` |
| `--widget-type=<type>` | Defines the widget architecture (`stateless` or `stateful`). | `stateless` |

---

## 📄 License

MIT
