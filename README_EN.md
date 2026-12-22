<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  An iOS messaging app built with pure SwiftUI and a simple MVVM architecture.

  English · [简体中文](README.md)
</div>

## Overview

XinChat is an open-source iOS messaging app built with a lightweight, approachable **simple MVVM + SwiftUI** architecture: `Core/Network` (network client and shared response envelopes), `Core/Services/<Domain>` (per-domain API definitions, DTO mapping, and realtime), `Core/Session` / `Core/Storage` (session state and Keychain storage), `Model` / `ViewModel` / `View` inside each `Feature/<Module>`, and `Core/Ui` (design system components). `AppContainer` creates the services and injects them into ViewModels, with zero `UIKit` dependencies.

> There is no forced split into Domain / Data / Presentation layers. DTOs live alongside their Service and map directly to Models, keeping the codebase easy to learn and iterate on for small-to-medium projects.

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
- Pure SwiftUI light/dark mode support, plus Debug server environment switcher in Settings

## Technology

| Category | Technology | Purpose |
| --- | --- | --- |
| Language | Swift | Application logic with Swift Concurrency |
| UI | SwiftUI | Pure declarative screens, haptics, and navigation |
| State | Observation (`@Observable`) | Reactive ViewModel state |
| Networking | Alamofire 5.12.2 | HTTP requests, validation, and DTO `async/await` decoding |
| Realtime | URLSessionWebSocketTask | Push events, heartbeat, and exponential backoff reconnect |
| Secure storage | Keychain Services | Access token storage |
| Architecture | Simple MVVM | Lightweight Model / Service / ViewModel / View split; DTOs live with their Service |
| Testing | Swift Testing (`XinChatTests`) | Unit tests for Services, Utils, and ViewModels |
| Dependencies | Swift Package Manager | Third-party package management |

## Architecture

```text
   View (SwiftUI)
        │  Intents / @Observable State
        ▼
    ViewModel ──────▶ Router (NavigationStack / Sheet)
        │
        ▼
  Service Protocol (Auth / Chat / Contact / Profile / Session / Realtime)
        ▲
        │  Implementations & DTO -> Model Mapping
  Core/Services/<Domain> (Service + API)
        │
        ▼
  Core/Network (NetworkClient · APIEndpoint · APIResponse · NetworkError)
  Core/Session (SessionManager) ── Core/Storage (KeychainStore)
```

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
│   │       ├── NetworkClient.swift          # Alamofire wrapper: URL building, auth, decoding, 401, error mapping
│   │       ├── NetworkClientProtocol.swift  # Client protocol + requestData / requestMessage helpers
│   │       ├── APIEndpoint.swift            # Request descriptor (path / method / parameters / headers / auth)
│   │       ├── HTTPMethod.swift             # Own HTTP method enum (isolates Alamofire)
│   │       ├── APIResponse.swift            # Shared NetworkResponse / PageData / PageMeta envelopes
│   │       ├── NetworkError.swift           # Unified network errors & user-facing messages
│   │       └── NetworkLogger.swift          # DEBUG request logging (never logs tokens or bodies)
│   ├── Storage/                             # Local persistence
│   │   └── KeychainStore.swift              # Keychain-backed access token storage
│   ├── Session/                             # Session management
│   │   ├── SessionManager.swift             # Persistent, @Observable session state
│   │   └── SessionManagerProtocol.swift
│   ├── Services/                            # Domain API services (API + Service + DTO mapping + protocol)
│   │   ├── Auth/                            # AuthAPI / AuthService / AuthServiceProtocol
│   │   ├── Chat/                            # ChatAPI / ChatService / ChatRealtimeClient (+ protocols)
│   │   ├── Contact/                         # ContactAPI / ContactService / ContactServiceProtocol
│   │   └── Profile/                         # UserAPI / ProfileService / ProfileServiceProtocol
│   ├── Ui/                                  # Design system components (Theme / Button / Dialog / Toast ...)
│   └── Util/                                # EmailValidator, TimeParser, CountdownTimer,
│                                            # LoadState, BadgeFormatter, error messaging, etc.
├── Feature/                                 # Feature modules (Model / View / ViewModel)
│   ├── Auth/                                # Login, verification code, password reset (+ Components)
│   ├── Chat/                                # Conversation list, chat detail
│   ├── Contact/                             # Contacts, add friend, friend requests
│   ├── Main/                                # MainTabView, routing coordinator, AppRootViewModel
│   └── Profile/                             # Profile & settings
└── Resources/                               # Assets.xcassets
Config/                                      # Info-Debug.plist / Info-Release.plist (per build configuration)
XinChatTests/                                # Unit test suite (Services / Utils / ViewModels / Mocks)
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
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' \
  test
```

## License

This project is available under the [MIT License](LICENSE).
