# TaskFlow

A simple task manager built with Flutter. Create and prioritize tasks, track your progress on a dashboard, and switch between light and dark themes. All data is stored locally on your device.

Built as part of **ASL Week 1**.

## Features

**Dashboard**
- Counts for total, completed, pending and high-priority pending tasks
- Preview of up to three pending tasks, with newly added tasks first

**Tasks**
- Add tasks with a title, optional description and priority (Low, Medium, High)
- Mark tasks as completed or pending
- Delete tasks
- Filter by All, Pending or Completed

**Profile**
- Edit your name, email and bio, with input validation
- View your task count, completed count and completion rate

**General**
- Light and dark themes, with your choice remembered
- Wider dashboard layout on screens over 600 px
- Offline storage using `shared_preferences`

## Tech Stack

- [Flutter](https://flutter.dev) and Dart
- Material widgets
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) for local storage
- `setState` for state management

## Getting Started

### Prerequisites

- Flutter 3.27 or newer
- An emulator, a physical device or Chrome

### Installation

```bash
git clone https://github.com/<your-username>/<your-repo>.git
cd <your-repo>
flutter pub get
flutter run
```

If you are starting from `main.dart` alone, create a project first:

```bash
flutter create taskflow
cd taskflow
flutter pub add shared_preferences
# replace lib/main.dart with the one from this repository
flutter run
```

## Project Structure

The app code lives in `lib/main.dart`, organized into sections:

| Section | Contents |
| --- | --- |
| Data models | `Task`, `Profile` and their JSON serialization |
| App and theme | Entry point, theme toggle, light and dark themes |
| Screens | `MainScreen`, `HomeScreen`, `TasksScreen`, `AddTaskScreen`, `ProfileScreen` |
| Shared widget | Task card used on the Home and Tasks screens |

## Input Rules

| Field | Rule |
| --- | --- |
| Task title | Required, 3 to 50 characters |
| Task description | Optional, up to 200 characters |
| Name | Required, at least 2 characters |
| Email | Required, valid email format |
| Bio | Optional, up to 150 characters |
