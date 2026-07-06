# Messengang

A personal Firebase-backed chat app, built as a portfolio/CV project.

## Tech stack

- **Flutter** 3.38.4 / Dart 3.10
- **State management**: Riverpod (`flutter_riverpod`, hand-written providers — no code generation)
- **Navigation**: `go_router`, with an auth-aware redirect guard
- **Backend**: Firebase (Auth, Cloud Firestore, Storage)
- **Architecture**: feature-based clean architecture (see below)

## Architecture

Each feature is a self-contained vertical slice with three layers:

```
lib/features/<feature>/
  domain/
    entities/        # plain Dart objects, no Firebase/Firestore imports
    repositories/     # abstract contracts the presentation layer depends on
  data/
    datasources/      # abstract contract + *Impl talking directly to Firebase
    models/           # DTOs mirroring a Firestore document shape
    mappers/          # convert data models <-> domain entities
    repositories/      # thin *RepositoryImpl composing datasource(s) + mapper
  presentation/
    providers/        # Riverpod providers/notifiers exposing entities to the UI
    screens/
    widgets/
```

Dependency direction is one-way: `presentation -> domain <- data`. The
presentation layer only ever sees domain entities and repository interfaces;
Firestore/Firebase types never leak past the `data` layer.

`lib/core/` holds cross-cutting pieces shared by every feature: the Material 3
theme, the `go_router` config, Firebase client providers, shared widgets
(avatar, loading indicator, alert dialog) and validators.

### Features

- **auth** — sign in/up, email verification, and the merged
  "Firebase Auth identity + Firestore profile" current-user stream. Also owns
  `UserProfileRemoteDataSource`, the shared datasource for the `user`
  collection that the `directory` and `chat` features reuse.
- **directory** — search for other users to start a conversation with.
- **chat** — 1:1 chat rooms: a real "Chats" list (Firestore-backed, with a
  last-message preview) and the message thread screen.
- **profile** — view/edit the current user's profile photo, sign out.
- **home** — the bottom-nav shell; "People" and "Calls" are intentionally
  simple placeholders (out of scope for this app).

## Running the app

```bash
flutter pub get
flutter run
```

Firebase is wired up via `android/app/google-services.json` (already
committed) for Android; iOS has no `GoogleService-Info.plist` in this repo.

## Testing

```bash
flutter analyze
flutter test
```

Repository-level unit tests use `fake_cloud_firestore` and
`firebase_auth_mocks` so they exercise real repository/datasource/mapper logic
without hitting a live Firebase project.

## Screenshots

<kbd>
  <img src="Images/1.jpg">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="Images/2.jpg">
</kbd>
<br/>
<br/>

<kbd>
  <img src="Images/3.jpg">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="Images/4.jpg">
</kbd>
  <br/>
  <br/>

<kbd>
  <img src="Images/5.jpg">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="Images/6.jpg">
</kbd>
  <br/>
  <br/>

<kbd>
  <img src="Images/7.jpg">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="Images/8.jpg">
</kbd>
  <br/>
  <br/>

<kbd>
  <img src="Images/9.jpg">
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="Images/11.jpg">
</kbd>
