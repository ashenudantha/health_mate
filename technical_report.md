# HealthMate – Personal Health Tracker App
## Technical Report

### 1. Architecture & Structure
The application follows a **Feature-Based Architecture** to ensure scalability and maintainability.

**Folder Structure:**
```
lib/
  features/
    health_records/
      models/       # Data models (HealthRecord)
      data/         # Database helper and data sources
      providers/    # State management (HealthProvider)
      screens/      # UI Screens (Dashboard, Add, List)
      widgets/      # Reusable widgets
  main.dart         # Entry point and App configuration
```

**State Management:**
The app uses **Provider** for state management. `HealthProvider` acts as the bridge between the UI and the Database, handling data fetching, updates, and notifying listeners of changes.

### 2. Database Integration
**Library:** `sqflite`
**Database Name:** `health_mate.db`

**Schema:**
The `health_records` table stores daily activity data.

```sql
CREATE TABLE health_records ( 
  id INTEGER PRIMARY KEY AUTOINCREMENT, 
  date TEXT NOT NULL,
  steps INTEGER NOT NULL,
  calories INTEGER NOT NULL,
  water INTEGER NOT NULL
)
```

**Sample Code (DatabaseHelper):**
```dart
// See lib/features/health_records/data/database_helper.dart for full implementation
Future<Database> _initDB(String filePath) async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, filePath);
  return await openDatabase(path, version: 1, onCreate: _createDB);
}
```

### 3. CRUD Operations
The application supports full Create, Read, Update, and Delete operations.

- **Create**: `addRecord(HealthRecord record)` in `HealthProvider` calls `DatabaseHelper.create`.
- **Read**: `loadRecords()` fetches all records. `totalStepsToday` etc. filter data in memory.
- **Update**: `updateRecord(HealthRecord record)` calls `DatabaseHelper.update`.
- **Delete**: `deleteRecord(int id)` calls `DatabaseHelper.delete`.

### 4. Third-Party Libraries
- **sqflite**: SQLite plugin for Flutter.
- **path**: Helper for file system paths.
- **provider**: State management.
- **intl**: Date formatting.

### 5. Test Cases

| Test Case ID | Description | Pre-Conditions | Steps | Expected Result |
| :--- | :--- | :--- | :--- | :--- |
| **TC-01** | **Add New Record** | App is open on Dashboard | 1. Tap "+" button.<br>2. Select Date.<br>3. Enter Steps: 5000, Cal: 200, Water: 1000.<br>4. Tap "Save". | Record saved. Dashboard updates to show totals. |
| **TC-02** | **View History** | Records exist | 1. Tap List icon on Dashboard.<br>2. Scroll list. | List displays all records sorted by date. |
| **TC-03** | **Delete Record** | At least one record exists | 1. Go to List Screen.<br>2. Tap Delete icon on a record.<br>3. Confirm dialog. | Record is removed from list and database. |

### Appendix: Deliverables
1.  **Source Code**: [Link to Source Code Folder]
2.  **APK File**: `build/app/outputs/flutter-apk/app-release.apk`
3.  **Technical Report**: This document.
