# Changelog

All notable changes to TaskFlow are documented in this file.

## [1.0.0] - 2024-12-28

### Added

#### Core Features
- **Todo CRUD Operations**: Create, read, update, delete tasks
- **Categories**: 7 color-coded categories (Personal, Work, Shopping, Health, Education, Finance, Other)
- **Priority Levels**: High, Medium, Low with icons and colors
- **Due Dates**: Date/time picker with smart labels (Today, Tomorrow)
- **Completion Status**: Toggle completion with animated checkbox

#### Advanced Features
- **Subtasks**: Add subtasks with individual completion tracking
- **Search**: Real-time search across title and description
- **Filters**: Filter by All/Active/Completed status
- **Category Filter**: Filter todos by category
- **Sorting**: Sort by Date Created, Due Date, Priority, or Alphabetical
- **Statistics Dashboard**: Visual insights with charts
- **Local Persistence**: SharedPreferences for offline data storage
- **Theme Toggle**: Dark/Light mode with persistence
- **Drag & Drop**: Reorder todos with drag and drop
- **In-App Notifications**: Overdue task banner alerts

#### UI/UX
- **Modern Design**: Premium look with gradients and animations
- **Responsive Layout**: Works on web, tablet, and mobile
- **Swipe to Delete**: Swipe left to delete with undo
- **Expandable Tiles**: Tap to show description and subtasks
- **Empty States**: Friendly messages when no todos exist
- **Google Fonts**: Inter font family for clean typography

### Technical
- **Provider**: State management
- **FL Chart**: Pie and progress charts
- **Material 3**: Latest Material Design

---

## Files Created

```
lib/
  main.dart
  models/
    todo.dart
    category.dart
    subtask.dart
  providers/
    todo_provider.dart
    theme_provider.dart
  services/
    storage_service.dart
  screens/
    home_screen.dart
    statistics_screen.dart
  widgets/
    todo_tile.dart
    add_todo_dialog.dart
    filter_bar.dart
    category_chip.dart
    statistics_card.dart
  theme/
    app_theme.dart
docs/
  FEATURES.md
  ARCHITECTURE.md
  CHANGELOG.md
```

### Modified
- `pubspec.yaml` - Added dependencies:
  - provider: ^6.1.0
  - shared_preferences: ^2.2.0
  - uuid: ^4.2.0
  - intl: ^0.19.0
  - fl_chart: ^0.66.0
  - google_fonts: ^6.1.0
