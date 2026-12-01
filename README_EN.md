<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  An iOS messaging app built with Swift, SwiftUI, and VIPER architecture.

  English · [简体中文](README.md)
</div>

## Overview

XinChat is an open-source iOS messaging app structured with enterprise-grade **VIPER + SwiftUI** architecture. Each feature module separates View, Interactor, Presenter, Entity, Router, and Builder behind strict protocols, paired with Domain/Data repository boundaries and a centralized Composition Root (`AppContainer`).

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
- Light and dark mode support, plus Debug server environment switcher in Settings

## Technology

| Category | Technology | Purpose |
| --- | --- | --- |
| Language | Swift | Application logic with Swift Concurrency |
| UI | SwiftUI | Declarative screens and navigation |
| State | Observation (`@Observable`) | Reactive Presenter state |
| Networking | Alamofire 5.12.0 | HTTP requests, validation, and `async/await` decoding |
| Realtime | URLSessionWebSocketTask | Push events, heartbeat, and exponential backoff reconnect |
| Secure storage | Keychain Services | Access token storage |
| Architecture | VIPER + Clean Repository | Strict separation of concerns & testability |
| Testing | Swift Testing (`XinChatTests`) | Unit tests for Presenters, Interactors, and Repositories |
| Dependencies | Swift Package Manager | Third-party package management |

## Architecture

```text
   View (SwiftUI)
        │  Intents / State
        ▼
    Presenter ──────▶ Router ──▶ Navigator / Builder
        │
        ▼
    Interactor
        │
        ▼
Repository Protocol (Domain)
        │
        ▼
  Repository Impl (Data) ──▶ NetworkClient Protocol ──▶ Alamofire
```

## Project Structure

```text
XinChat/
├── App/                                   # App entry, DI container, and AppRoot VIPER module
├── Core/
│   ├── Config/AppEnvironment.swift        # Multi-environment configuration (Dev/Stag/Prod)
│   ├── Session/                           # KeychainStore & SessionManager
│   ├── Network/                           # APIEndpoint, AuthAPI, ChatAPI, NetworkClient
│   ├── Realtime/                          # WebSocket realtime client
│   ├── Domain/                            # Domain entities & repository protocols
│   ├── Data/                              # Repository implementations
│   └── DesignSystem/                      # Theme tokens & reusable SwiftUI components
└── Features/                              # Feature VIPER modules
    ├── MainTab/                           # Main TabView & navigation coordinator
    ├── Auth/                              # Login, PasswordInput, VerifyCodeInput, ResetPassword, Policy
    ├── Chat/                              # ConversationList, ChatDetail
    ├── Contacts/                          # ContactsList, AddFriend, FriendRequests
    └── Profile/                           # Profile & Settings
XinChatTests/                              # Swift Testing unit test suite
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
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## License

This project is available under the [MIT License](LICENSE).
