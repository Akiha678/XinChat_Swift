<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  An iOS messaging app built with pure SwiftUI and a simple MVVM architecture.

  English · [简体中文](README.md)
</div>

## Overview

XinChat is an open-source iOS messaging app built with a lightweight, approachable **simple MVVM + SwiftUI** architecture: `Models` (plain data models), `Services` (API definitions, DTO-to-model mapping, networking, WebSocket, and secure local storage), `ViewModels` (screen state and business logic), and `Views` (SwiftUI screens and `DesignSystem` components). `AppContainer` creates the services and injects them into ViewModels, with zero `UIKit` dependencies.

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
  Service Protocol (Auth / Chat / Session / Realtime)
        ▲
        │  Implementations & DTO -> Model Mapping
  Services (Service + API + NetworkClient + Realtime + Keychain/Session)
```

## Project Structure

```text
XinChat/
├── App/
│   ├── AppEnvironment.swift                 # Multi-environment config (Dev/Stag/Prod via Config/Info-*.plist)
│   ├── AppContainer.swift                   # Composition root: creates Services & ViewModel factories
│   └── XinChatApp.swift                     # SwiftUI @main entry
├── Models/                                  # Plain data models (struct / enum)
│   ├── AuthModels.swift                     # Login mode, authenticated user & session
│   ├── ChatModels.swift                     # Contact, friend request, conversation, message & display models
│   ├── ContactsModels.swift                 # Contacts / friend request screen models
│   ├── ProfileModels.swift                  # Profile screen models
│   └── PolicyType.swift                     # Policy documents
├── Services/                                # Networking, realtime, and local storage
│   ├── APIEndpoint.swift                    # Endpoint definitions
│   ├── AuthAPI.swift / ChatAPI.swift / UserAPI.swift
│   ├── APIResponse.swift                    # Shared NetworkResponse / PageData / MsgResponse types
│   ├── NetworkClient.swift / NetworkError.swift
│   ├── AuthService.swift                    # Private DTOs + toModel() mapping
│   ├── ChatService.swift                    # Contacts/messages DTOs + toModel() mapping
│   ├── ChatRealtimeClient.swift             # WebSocket push, heartbeat, and reconnect
│   ├── KeychainStore.swift
│   ├── SessionManager.swift                 # Persistent session state
│   └── *Protocol.swift                      # Service / Session / Realtime protocols
├── ViewModels/                              # Screen state & logic (@Observable)
│   ├── AppRootViewModel.swift / MainTabViewModel.swift
│   └── Auth/ · Chat/ · Contacts/ · Profile/
├── Views/                                   # SwiftUI views
│   ├── AppRootView.swift
│   ├── Auth/ · MainTab/ · Chat/ · Contacts/ · Profile/
│   └── DesignSystem/                        # Theme, Components, Extensions
├── Utils/                                   # EmailValidator, TimeParser, CountdownTimer,
│                                            # LoadState, BadgeFormatter, error messaging, etc.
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
