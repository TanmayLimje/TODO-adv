# TaskFlow - Architecture

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/                      # Data models
│   ├── todo.dart               # Todo model with serialization
│   ├── category.dart           # Category & Priority enums
│   └── subtask.dart            # Subtask model
├── providers/                   # State management
│   ├── todo_provider.dart      # Todo CRUD & filtering
│   └── theme_provider.dart     # Theme switching
├── services/                    # Business logic
│   └── storage_service.dart    # SharedPreferences wrapper
├── screens/                     # Full page views
│   ├── home_screen.dart        # Main todo list
│   └── statistics_screen.dart  # Analytics dashboard
├── widgets/                     # Reusable components
│   ├── todo_tile.dart          # Individual todo card
│   ├── add_todo_dialog.dart    # Create/edit dialog
│   ├── filter_bar.dart         # Status & category filters
│   ├── category_chip.dart      # Category & priority chips
│   └── statistics_card.dart    # Stats visualizations
└── theme/
    └── app_theme.dart          # Light & dark themes
```

## State Management

Using **Provider** package for reactive state management:

```
MaterialApp
  └── MultiProvider
        ├── ThemeProvider (dark/light mode)
        └── TodoProvider (all todo operations)
```

### TodoProvider
- Manages list of todos
- CRUD operations (add, update, delete, toggle)
- Filtering (status, category, search)
- Sorting (date, priority, alphabetical)
- Statistics computation
- Persistence via StorageService

### ThemeProvider
- Theme mode toggle
- Persisted preference

## Data Flow

```
User Action → Provider Method → Update State → notifyListeners() → UI Rebuild
                    ↓
            StorageService.save()
                    ↓
            SharedPreferences (Local)
```

## Dependencies

| Package | Purpose |
|---------|---------|
| provider | State management |
| shared_preferences | Local persistence |
| uuid | Unique ID generation |
| intl | Date formatting |
| fl_chart | Statistics charts |
| google_fonts | Premium typography |

## Design System

### Colors
- **Primary**: Indigo (#6366F1)
- **Secondary**: Pink (#EC4899)
- **Success**: Emerald (#10B981)
- **Warning**: Amber (#F59E0B)
- **Error**: Red (#EF4444)

### Typography
Google Fonts "Inter" family for modern, clean text.

### Components
All components use consistent:
- Border radius: 10-16px
- Padding: 12-20px
- Subtle shadows
- Smooth animations (200ms)
