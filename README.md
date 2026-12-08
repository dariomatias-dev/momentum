<br>
<div align="center">
<img src="https://img.shields.io/badge/Flutter-3.50.1-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter: 3.50.1">
<img src="https://img.shields.io/badge/Dart-SDK%20^3.14.0-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart: SDK ^3.14.0">
<img src="https://img.shields.io/badge/Material%203-Expressive-0B57D0?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3 Expressive">
<img src="https://img.shields.io/badge/Architecture-Layered%20MVVM-green?style=for-the-badge" alt="Architecture: Layered MVVM">
<img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android">
</div>
<br>

<p align="center">
<strong>English</strong> · <a href="README.pt-BR.md">Português (BR)</a> · <a href="README.es.md">Español</a>
</p>

<h1 align="center">Momentum</h1>

<p align="center">
Tasks, habits and daily progress in a local Flutter app built with <strong>Material 3 Expressive</strong>.
<br>
<a href="#about-the-project"><strong>Explore the docs »</strong></a>
</p>

## Table of Contents

- [About the Project](#about-the-project)
- [Preview](#preview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
- [Commands](#commands)
- [Testing](#testing)
- [Documentation](#documentation)
- [Author](#author)

## About the Project

Momentum brings tasks and habits together and turns the day into visible
progress: a weekly momentum score, habit streaks and an activity map.

The app is fully local, with no account and no network. The interface follows
**Material 3 Expressive** with its own identity:

- **Shape-morphing UI:** buttons, checks and indicators change shape with
  physical springs.
- **Motion with a cause:** every animation answers an action and respects
  "Reduce motion".
- **Feedback on every action:** toasts, "Undo", confirmations and haptics.
- **Performance as a requirement:** cached derived state, no idle animations
  and isolated repaints.

The interface is in Brazilian Portuguese.

## Preview

<div align="center">
<img src="test/golden/00_splash.png" width="200" alt="Launch"/>
<img src="test/golden/01_today.png" width="200" alt="Today"/>
<img src="test/golden/02_tasks.png" width="200" alt="Tasks"/>
<img src="test/golden/03_habits.png" width="200" alt="Habits"/>
<img src="test/golden/04_habit_detail.png" width="200" alt="Habit details"/>
<img src="test/golden/05_stats.png" width="200" alt="Statistics"/>
<img src="test/golden/07_task_editor.png" width="200" alt="New task"/>
<img src="test/golden/09_settings.png" width="200" alt="Settings"/>
<img src="test/golden/12_today_dark.png" width="200" alt="Today in dark theme"/>
</div>

> The screenshots are the golden tests in `test/golden/` and are regenerated
> on every visual change.

## Features

| Feature | Description |
| --- | --- |
| Today | Daily progress with partial credit for checklists and counters, scheduled habits, tasks in manual or automatic order (overdue, time, priority). Evening card moves unfinished tasks to tomorrow in one tap; weekly recap on Sundays. |
| Tasks | Groups by due date (Overdue, Today, Tomorrow…), search, filters by state and category. Time of day, repeat (daily, chosen weekdays, monthly), checklist and reminder. Swipe to complete or delete, with "Undo". |
| Habits | Configurable weekdays, numeric goals ("8 glasses"), days off that keep the streak, reminders, search, filters and drag to reorder. Current and best streak, 30-day rate and an editable calendar history. |
| Statistics | Weekly momentum score, best day and strongest habit, completions per day, 18-week activity map, categories, per-habit consistency and achievements (7/30/100-day streaks, 100 tasks, perfect days). |
| Navigation | Bottom bar whose indicator follows the gesture; swipe sideways to switch screens. |
| Settings | Theme, palette and color style, dynamic color, reduce motion, haptics, reminders and weekly summary notifications (with guidance when the permission is denied or blocked), JSON backup export and import, sample data and data erasure. |
| Privacy | Everything is stored on the device, with no account and no network. |

## Tech Stack

| Role | Technology |
| --- | --- |
| Framework | Flutter 3.50.1, Dart SDK ^3.14.0 |
| Components | `material_ui` 1.1 (Material 3 Expressive) |
| Color | `dynamic_color` 2.1 (wallpaper colors on Android 12+) |
| Persistence | `shared_preferences` 2.5 (versioned JSON documents) |
| Notifications | `flutter_local_notifications` 23 with `timezone` and `flutter_timezone`; `permission_handler` 13 |
| Design system | `packages/app_ui` (local package) |
| Backup | `file_picker` 13 (save and open JSON files) |
| Localization | `intl` 0.20 (pt-BR) |
| Typography | Roboto Flex (variable font, bundled) |

## Architecture

Layered MVVM organized by feature, as recommended by the
[Flutter architecture guide](https://docs.flutter.dev/app-architecture):

```
View (widgets) -> ViewModel (cached derived state) -> Repository (source of truth) -> Storage
```

```
lib/
├── app/       composition: MaterialApp, themes, dependency injection
├── domain/    immutable models, business rules, use cases
├── data/      repositories and persistence services
├── ui/
│   ├── core/  base view model, domain-to-visual mappings
│   └── <screen>/view_models + widgets
└── utils/

packages/
└── app_ui/    design system: tokens, theme, motion, shapes, components
```

Layer rules are enforced by `test/architecture_test.dart`.

> Layers, data flow and how to create a view model:
> [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) (in Portuguese)

## Getting Started

### Prerequisites

- [FVM](https://fvm.app). The Flutter version is pinned in `.fvmrc` (3.50.1).
- Android SDK, to run on a device or emulator.

### Installation

```bash
# Install the project's Flutter version
fvm install

# Install dependencies
fvm flutter pub get

# Run the app
fvm flutter run
```

## Commands

| Command | Description |
| --- | --- |
| `fvm flutter analyze` | Lints, including import ordering and package imports. |
| `fvm flutter test --exclude-tags golden` | Unit, widget and architecture tests. |
| `fvm flutter test test/golden` | Compares screens against the reference screenshots. |
| `fvm flutter test test/golden --update-goldens` | Regenerates the screenshots after a visual change. |
| `cd packages/app_ui && fvm flutter test` | Design system tests and component gallery goldens. |
| `fvm flutter run --profile` | Runs in profile mode to measure performance. |

## Testing

| File | Covers |
| --- | --- |
| `test/domain_test.dart` | `Insights` rules, models and shapes. |
| `test/features_test.dart` | Recurrence, counters, days off, backup, reminder plan, achievements and weekly recap. |
| `test/features_ui_test.dart` | Today view model (plan tomorrow, recap, manual order) and backup export and import. |
| `test/app_test.dart` | Widget flows: create and complete a task, navigate tabs, FAB menu. |
| `test/permissions_test.dart` | Notification permission: first ask, denial, blocked with system settings, revoked. |
| `test/architecture_test.dart` | Dependency rules between layers. |
| `test/golden/` | Reference screenshots rendered with the real fonts (tag `golden`). |

## Documentation

The technical documents are written in Portuguese.

| Document | Contents |
| --- | --- |
| [Architecture](docs/ARCHITECTURE.md) | MVVM layers, data flow, dependency rules and persistence. |
| [Design system](docs/DESIGN_SYSTEM.md) | Color, typography, shapes, motion, feedback, components and brand. |
| [Performance](docs/PERFORMANCE.md) | Performance rules and how to measure. |

## Author

Developed by **Dário Matias**:

- **Portfolio**: [dariomatias-dev](https://dariomatias-dev.com)
- **GitHub**: [dariomatias-dev](https://github.com/dariomatias-dev)
- **Email**: [dariomatias.dev@gmail.com](mailto:dariomatias.dev@gmail.com)
- **Instagram**: [@dariomatias_dev](https://instagram.com/dariomatias_dev)
- **LinkedIn**: [linkedin.com/in/dariomatias-dev](https://linkedin.com/in/dariomatias-dev)
