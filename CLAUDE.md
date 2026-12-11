# CLAUDE.md

Engineering notes for working in this codebase: how it's built, how it's structured, and the conventions new code is expected to follow.

## Project Overview

NetWork is a SwiftUI iOS app for tennis players to find hitting partners. Players post "hits" (a time and court to play), others request to join, and the poster accepts. The app also includes friends, real-time chat, and a swipeable marketplace of player services (stringing, lessons, paid hits).

**Stack:** SwiftUI, Swift Concurrency (async/await, `@MainActor`), Firebase (Auth, Firestore, Storage), Google Places API.

## Build & Run

This is a pure Xcode project — no SPM manifest, CocoaPods, or Makefile.

- **Build/Run:** Open `NetWork.xcodeproj` in Xcode, select a simulator, and press ⌘R.
- **API Keys:** `Secrets.xcconfig` (git-ignored) is injected at build time via `Info.plist`; the `Secrets` enum reads the values from the bundle at runtime.
- **Firebase:** `GoogleService-Info.plist` must be present for Firebase to initialize.
- **Tests:** `NetWorkTests` uses Swift Testing (`@Test`, `#expect`). Run with ⌘U in Xcode. Unit tests cover logic in isolation; Firebase-backed services are replaced with fakes rather than called directly.

## Architecture

**MVVM with a Service Layer**, applied consistently across every feature:

```
View  →  ViewModel (@MainActor, ObservableObject)  →  Service  →  Firebase / URLSession
```

- **ViewModels** are `final class`, always `@MainActor`, and expose `@Published` state.
- **Services** own all Firebase and network I/O. They are stateless structs, except the `CurrentUserService` singleton.
- **Navigation** is SwiftUI-native (`NavigationStack`, `navigationDestination`, `sheet`); there is no coordinator layer.
- **Auth routing:** `AuthState` holds `isAuthenticated`. `NetWorkApp` shows `HomeView` only when it's true and a user ID exists, passing `currentUserID` down; otherwise it shows `ContentView` (the start screen), whose `.id(UUID())` resets it to a fresh state after sign-out.
- **Shared behavior via protocols:** `UserProfileDataProvider` lets one profile UI render either the current user or another user; `HitRequestTracking` gives any ViewModel that shows hit posts the same send/cancel/accept request logic through a protocol extension.

## Directory Layout

```
NetWork/
├── App/                  # Entry point, AppDelegate (Firebase init), AuthState, root ContentView/HomeView
├── Core/
│   ├── Constants/        # FirestoreKeys — collection and field names
│   ├── Extensions/       # Date timing helpers, Color, layout helpers
│   ├── Models/           # Shared data types (UserProfile, HitPost, HitRequest, ConfirmedHit, BusinessCard, Message, UserStub, ...)
│   ├── Protocols/        # UserProfileDataProvider, HitRequestTracking
│   └── Services/         # Shared services (GooglePlacesService)
├── Features/
│   ├── Authentication/   # Login, Signup, AuthenticationManager (singleton)
│   ├── Hits/             # Main feed of open hit posts, filters, and join requests (HitRequestService)
│   ├── Post/             # Create a hit with Google Places location autocomplete; review requesters
│   ├── ConfirmedHits/    # Upcoming and past hits the user has been accepted into
│   ├── Business/         # Swipeable card stack of player services (stringing, lessons, paid hits)
│   ├── Chat/             # Real-time Firestore messaging and conversation list
│   ├── Friends/          # Friend requests, inbox, and friend counts (FriendService)
│   ├── Profile/          # Current-user and other-user profiles, each with its own service and view model
│   ├── Search/           # User search (Firestore)
│   └── Settings/         # Profile and service-card editing, photo upload (Firebase Storage), sign-out
└── Reusables/            # Shared UI: CustomTabView, InputView, LoadingButton, PlaceSuggestionView, ...
```

## Key Conventions

- **Firestore keys:** collection and field names come from `FirestoreKeys`; never hard-code Firestore strings.
- **Concurrency:** Firebase types aren't fully `Sendable`-annotated, so imports that trigger Sendable warnings use `@preconcurrency import`.
- **Overlapping async work:** when a user action can fire repeatedly (search typing, picker toggles, Save taps), the ViewModel either keeps the in-flight `Task` and cancels it before starting a new one, or guards with a flag like `isSaving`, so stale results never overwrite newer ones and writes are never duplicated.
- **Firestore listeners** are stored as `ListenerRegistration` and removed in `deinit`.
- **`UserStub`** is a lightweight value type used when a full `UserProfile` isn't needed (e.g., friend lists, search results).
- **Singletons:** `AuthenticationManager.shared` and `CurrentUserService.shared`; do not create additional instances.
- **Current user ID:** views receive `currentUserID` from `HomeView`; services and view models read it with `guard let` and throw `AuthError.notSignedIn` (or return early). Never fall back to `?? ""`.
- **No force-unwraps:** optionals are handled with `guard let`, `if let`, or `??`.
- **Google Places** calls are made directly via `URLSession` in `GooglePlacesService`; the key comes from `Secrets.googlePlacesAPIKey`.
