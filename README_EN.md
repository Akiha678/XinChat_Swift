<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  An iOS messaging app built with pure SwiftUI and a simple MVVM architecture.

  English · [简体中文](README.md)
</div>

## Overview

XinChat is an open-source iOS messaging app built with a lightweight, approachable **simple MVVM + SwiftUI** architecture: `Core/Network` (network client and shared response envelopes), `Core/Services/<Domain>` (per-domain API definitions, services, and realtime), `Core/Session` / `Core/Storage` (session state and Keychain storage), `Model` / `Navigation` / `ViewModel` / `View` inside each `Feature/<Module>`, and `Core/Ui` (design system components). `AppContainer` creates the services and injects them into ViewModels, with zero `UIKit` dependencies.

> There is no extra DTO / Domain / Data layer: models conform to `Decodable` and services decode server JSON directly, keeping a simple MVVM + SwiftUI codebase that is easy to learn and iterate on for small-to-medium projects.

## 📱 Project View

<table>
  <tr>
    <td><img src="docs/preview/ChatList.PNG" alt="Chat List"/></td>
    <td><img src="docs/preview/Contacts.PNG" alt="Contacts"/></td>
    <td><img src="docs/preview/AddFriend.PNG" alt="Add Friend"/></td>
  </tr>
</table>

## Features

- Three-tab main interface (Messages, Contacts, Profile) with isolated `NavigationStack`s
- Email verification code login (auto-registration for new emails), password login, password reset, and policy viewer
- Keychain-backed `SessionManager` for persistent login state and logout
- Profile screen refreshes the latest user profile on appear and syncs it back to the session
- Realtime conversation list refresh, unread counters, and tab badges
- Chat bubbles, history sync, WebSocket message deduplication, and message sending
- Parallel contacts & friend requests loading, pull-to-refresh, and retry handling
- Debounced user search and friend request submission with duplicate protection
- Friend request inbox with pending counter and accept/reject actions
- Pure SwiftUI light/dark mode support, plus a Debug-only server environment switcher in Settings (switching signs out automatically); Release builds are locked to production

## Technology

| Category | Technology | Purpose |
| --- | --- | --- |
| Language | Swift | Application logic with Swift Concurrency |
| UI | SwiftUI | Pure declarative screens, haptics, and navigation |
| State | Observation (`@Observable`) | Reactive ViewModel state |
| Networking | Alamofire 5.12.2 | HTTP requests, validation, and model `async/await` decoding |
| Realtime | URLSessionWebSocketTask | Push events, heartbeat, and exponential backoff reconnect |
| Secure storage | Keychain Services | Access token storage |
| Architecture | Simple MVVM | Lightweight Model / Service / ViewModel / View split; models decode server JSON directly |
| Testing | Swift Testing (`XinChatTests`) | Unit tests for Network, Services, Models, Utils, ViewModels, and Dialog |
| Hot reload | Inject 1.6.0 | Live-refresh SwiftUI views on Debug simulator builds (no-op in Release) |
| Dependencies | Swift Package Manager | Third-party package management |

## Architecture

```text
   View (SwiftUI)
        │  Intents / @Observable State
        ▼
    ViewModel ──────▶ Router (AuthRouter / MainTabRoute)
        │
        ▼
  Core/Services/<Domain> (AuthService / ChatService / ContactService / ProfileService)
        │
        ▼
  Core/Network (NetworkClient · APIEndpoint · APIResponse · NetworkError)
  Core/Session (SessionManager) ── Core/Storage (KeychainStore)
```

> The project uses no Protocol abstractions: every layer depends on concrete types created and injected by `AppContainer`. Unit tests isolate networking with subclass test doubles (`Mock*` / `Spy*`) and a `URLProtocol` stub; there is no separate Domain / Data / DTO layer.

## Project Structure

```text
XinChat/
├── App/                                     # App entry & dependency assembly
│   ├── XinChatApp.swift                     # SwiftUI @main entry
│   ├── AppContainer.swift                   # Composition root: creates Services & ViewModel factories
│   ├── AppRootView.swift                    # Root coordinator (auth flow / main tabs)
│   └── AppEnvironment.swift                 # Multi-environment config (Dev/Stag/Prod via Config/Info-*.plist)
├── Core/                                    # Shared infrastructure
│   ├── Network/                             # Networking foundation (business layer never depends on the third-party library)
│   │   └── HTTP/                            # HTTP component (WebSocket will live in a sibling folder)
│   │       ├── NetworkClient.swift          # Alamofire wrapper (with requestData / requestMessage helpers)
│   │       ├── APIEndpoint.swift            # Request descriptor struct (path / method / parameters / headers / auth)
│   │       ├── HTTPMethod.swift             # Own HTTP method enum (isolates Alamofire)
│   │       ├── APIResponse.swift            # Shared NetworkResponse / PageData / PageMeta envelopes
│   │       ├── NetworkError.swift           # Unified network errors & user-facing messages
│   │       └── NetworkLogger.swift          # DEBUG request logging (never logs tokens or bodies)
│   ├── Storage/                             # Local persistence
│   │   └── KeychainStore.swift              # Keychain-backed access token storage
│   ├── Session/                             # Session management
│   │   └── SessionManager.swift             # Persistent, @Observable session state
│   ├── Services/                            # Domain API services (API + Service, decoding directly into models)
│   │   ├── Auth/                            # AuthAPI / AuthService
│   │   ├── Chat/                            # ChatAPI / ChatService / ChatRealtimeClient
│   │   ├── Contact/                         # ContactAPI / ContactService
│   │   └── Profile/                         # ProfileAPI (UserAPI) / ProfileService
│   ├── Ui/                                  # Design system components (Theme / Button / Dialog / Toast ...)
│   └── Util/                                # EmailValidator, TimeParser, CountdownTimer,
│                                            # LoadState, BadgeFormatter, error messaging, etc.
├── Feature/                                 # Feature modules (Model / Navigation / View / ViewModel)
│   ├── Auth/                                # Login, verification code, password reset
│   ├── Chat/                                # Conversation list, chat detail
│   ├── Contact/                             # Contacts, add friend, friend requests
│   ├── Main/                                # MainTabView, MainTabRoute, AppRootViewModel
│   └── Profile/                             # Profile & settings
└── Resources/                               # Assets.xcassets
Config/                                      # Info-Debug.plist / Info-Release.plist (per build configuration)
XinChatTests/                                # Unit tests (Core/Ui · Models · Network · Services · Utils · ViewModels · Mocks)
```

## Getting Started

```bash
# Build
xcodebuild \
  -project XinChat.xcodeproj \
  -scheme XinChat \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO \
  build

# Run unit tests
xcodebuild \
  -project XinChat.xcodeproj \
  -scheme XinChat \
  -destination 'platform=iOS Simulator,name=iPhone 17e' \
  test
```

> Debug simulator builds are wired for Inject hot reloading: install and launch [InjectionIII](https://github.com/johnno1962/InjectionIII) and view edits refresh instantly; in Release builds the calls are no-ops and need no cleanup.

## License

This project is available under the [MIT License](LICENSE).
