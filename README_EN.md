<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  An iOS messaging app built with pure SwiftUI and Clean Architecture + MVVM.

  English · [简体中文](README.md)
</div>

## Overview

XinChat is an open-source iOS messaging app structured with enterprise-grade **Clean Architecture + MVVM + SwiftUI**. The codebase cleanly separates `Domain` (pure entities, repository/service interfaces, utilities), `Data` (wire DTOs, Alamofire networking, WebSocket client, Keychain/Session storage, repository implementations), and `Presentation` (`DesignSystem` + scene-based `Models`, `ViewModels`, `Views`, `Navigation`), wired together by a factory-based Composition Root (`AppContainer`) with zero `UIKit` dependencies.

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
| Architecture | Clean Architecture + MVVM | Strict Domain / Data / Presentation boundaries & factory DI |
| Testing | Swift Testing (`XinChatTests`) | Layered unit tests for Domain, Data, and ViewModels |
| Dependencies | Swift Package Manager | Third-party package management |

## Architecture

```text
   View (SwiftUI)
        │  Intents / @Observable State
        ▼
    ViewModel ──────▶ Router (NavigationStack / Sheet)
        │
        ▼
  Domain Interfaces (Repository / Session / Realtime Protocols)
        ▲
        │  Implementations & DTO -> Domain Mapping
   Data Layer (Repositories / Network / Realtime / Storage / DTOs)
```

## Project Structure

```text
XinChat/
├── App/
│   ├── Config/AppEnvironment.swift          # Multi-environment configuration (Dev/Stag/Prod)
│   ├── DI/AppContainer.swift                # Composition Root & scene/ViewModel factories
│   └── XinChatApp.swift                     # SwiftUI @main entry
├── Domain/                                  # Pure domain layer (zero UI/networking dependencies)
│   ├── Entities/                            # AuthEntities, ChatEntities
│   ├── Interfaces/                          # Repository / Session / Realtime protocols
│   └── Utils/                               # EmailValidator, TimeParser
├── Data/                                    # Data implementations
│   ├── DTOs/                                # AuthDTOs, ChatDTOs (+ domain mapping)
│   ├── Network/                             # APIEndpoint, AuthAPI, ChatAPI, NetworkClient, NetworkError
│   ├── Realtime/                            # ChatRealtimeClient
│   ├── Repositories/                        # AuthRepository, ChatRepository
│   └── Storage/                             # KeychainStore, SessionManager
├── Presentation/                            # Presentation layer
│   ├── DesignSystem/                        # Theme, Components, Extensions
│   └── Feature/                             # Root, Auth, MainTab, Chat, Contacts, Profile
│       └── <Feature>/                       # Models / Navigation / ViewModels / Views
└── Resources/                               # Assets.xcassets, Info.plist
XinChatTests/                                # Mirrored unit test suite (Domain / Data / Presentation / Mocks)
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
