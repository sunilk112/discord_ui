# Discord Clone (Flutter)

A Discord-style chat app built with **Clean Architecture** and **Riverpod**.

**Features**
- Splash with session-based routing
- Login / Signup — validated forms, social sign-in row, gradient hero
- Home — server rail, DM list with an **Active Now** row, per-server channel list
- Chat — grouped messages, **date separators**, **emoji reactions** (long-press
  to react, tap a chip to toggle) with optimistic updates, optimistic send
- Friends — Online / All / Pending tabs with accept/decline requests
- Community — server discovery with join/leave
- Profile — account sections, status, sign out

> Auth and data are **mock/local** (no backend). Any email + a 6+ char password
> logs you in, and the session is persisted with `shared_preferences`. The layer
> boundaries are kept clean so the mock data sources can be swapped for a real
> API/WebSocket without touching the domain or presentation layers.

## Tech

- **State management:** Riverpod 3 (`Notifier` / `AsyncNotifier`, no codegen)
- **Routing:** go_router (auth-guarded redirects)
- **Typography:** google_fonts (Inter)
- **Persistence:** shared_preferences

## Architecture

Per-feature Clean Architecture. Each feature is split into three layers, and
dependencies only ever point **inward** (`presentation → domain ← data`).

```
lib/
├── core/                        # cross-cutting concerns
│   ├── theme/                   # colors, dark theme
│   ├── router/                  # go_router config + route paths
│   ├── error/                   # Failure hierarchy
│   ├── usecase/                 # UseCase contract
│   ├── utils/                   # Result type, validators, formatters
│   ├── widgets/                 # shared widgets (avatar)
│   └── providers/               # core DI (SharedPreferences)
└── features/
    ├── auth/
    │   ├── domain/              # UserEntity, AuthRepository, use cases
    │   ├── data/                # UserModel, local data source, repo impl
    │   └── presentation/        # providers, AuthController, login/signup
    ├── splash/presentation/
    ├── chat/{domain,data,presentation}/      # conversations, messages, reactions
    ├── community/{domain,data,presentation}/ # servers + channels + discovery
    ├── friends/{domain,data,presentation}/   # friends list + requests
    └── home/presentation/       # shell: server rail, DM list, profile, nav
```

### Layer responsibilities

- **domain** — pure Dart. Entities, abstract repository contracts, and use cases.
  No Flutter or serialization here.
- **data** — models (JSON ↔ entity), data sources (mock/local), and repository
  implementations returning a `Result<T>` (success / `Failure`).
- **presentation** — Riverpod providers wire the DI graph
  (`dataSource → repository → useCase`), controllers hold UI state, and widgets
  render it.

### Flow example (send a message)

`ChatScreen` → `MessagesController.send()` → `SendMessage` use case →
`ChatRepository` → `ChatMockDataSource`. The controller adds an **optimistic**
message immediately, then reconciles it when the data source confirms.

## Run

```bash
flutter pub get
flutter run        # mobile / desktop
flutter run -d chrome
```

## Verify

```bash
flutter analyze    # 0 issues
flutter test       # validator unit tests
```
