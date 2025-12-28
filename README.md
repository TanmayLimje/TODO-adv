# TODO Advance

A beautiful and feature-rich Flutter todo application with categories, priorities, subtasks, statistics, and more.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

## ✨ Features

### 📝 Task Management
- **Create, Edit & Delete Tasks** - Full CRUD operations for todos
- **Rich Task Details** - Add title, description, due date, and more
- **Subtasks** - Break down tasks into smaller, manageable subtasks with progress tracking
- **Drag & Drop Reordering** - Easily reorder your tasks

### 🏷️ Categories
Organize your tasks with predefined categories:
- 👤 Personal
- 💼 Work
- 🛒 Shopping
- ❤️ Health
- 📚 Education
- 💰 Finance
- ⚪ Other

### 🎯 Priorities
Set task importance with three priority levels:
- 🔴 **High** - Urgent tasks
- 🟡 **Medium** - Regular tasks
- 🟢 **Low** - Can wait

### 📊 Statistics & Analytics
- View completion statistics with beautiful charts
- Track productivity over time
- Category-based breakdown

### 🔔 Smart Notifications
- Overdue task alerts
- Due today reminders
- In-app notification banners

### 🎨 Theme Support
- Light mode
- Dark mode
- Persistent theme preference

### 🔍 Filtering & Search
- Filter by category
- Filter by priority
- Filter by status (All, Active, Completed, Overdue, Due Today)
- Sort by various criteria

### 📱 Responsive Design
- Adaptive layout for mobile and tablet
- Wide layout support for larger screens

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (^3.10.4)
- Dart SDK

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd flutter_application_1
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `shared_preferences` | Local data persistence |
| `uuid` | Unique ID generation |
| `intl` | Date formatting |
| `fl_chart` | Statistics charts |
| `google_fonts` | Premium typography |

## 🏗️ Project Structure

```
lib/
├── main.dart              # App entry point
├── models/
│   ├── todo.dart          # Todo model
│   ├── category.dart      # Category & Priority enums
│   └── subtask.dart       # Subtask model
├── providers/
│   ├── todo_provider.dart   # Todo state management
│   └── theme_provider.dart  # Theme state management
├── screens/
│   ├── home_screen.dart      # Main todo list screen
│   └── statistics_screen.dart # Statistics dashboard
├── services/
│   └── storage_service.dart  # Local persistence
├── theme/
│   └── app_theme.dart        # App theming
└── widgets/
    ├── add_todo_dialog.dart    # Add/Edit todo dialog
    ├── category_chip.dart      # Category selection chip
    ├── filter_bar.dart         # Filtering controls
    ├── notification_banner.dart # In-app notifications
    ├── statistics_card.dart    # Statistics display
    └── todo_tile.dart          # Todo list item
```

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!
