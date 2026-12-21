<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  一个使用纯 SwiftUI 与 Clean Architecture + MVVM 架构构建的 iOS 即时通讯应用项目。

  [English](README_EN.md) · 简体中文
</div>

## 项目简介

XinChat 是一个持续开发中的开源 iOS 通讯应用。项目采用企业主流的 **Clean Architecture + MVVM + SwiftUI** 分层架构：以 `Domain`（纯领域实体与接口协议）/ `Data`（DTO 映射、网络、WebSocket 与本地安全存储）/ `Presentation`（`DesignSystem` + 各业务模块 `Models` / `ViewModels` / `Views` / `Navigation`）严格解耦，并通过 Composition Root（`AppContainer`）完成场景装配与依赖注入，零 `UIKit` 依赖。

当前版本提供邮箱验证码/密码登录、账号找回、协议查看、消息列表、单聊详情、远端联系人、添加好友、好友申请收件箱以及个人中心设置等完整业务模块。

## 📱 项目预览

<table>
  <tr>
    <td><img src="docs/preview/ChatList.PNG" alt="聊天列表"/></td>
    <td><img src="docs/preview/Contacts.PNG" alt="联系人"/></td>
    <td><img src="docs/preview/AddFriend.PNG" alt="添加好友"/></td>
  </tr>
</table>

## 功能

- 三栏主界面：消息、联系人、我的（各 Tab 独立 `NavigationStack`）
- 邮箱验证码登录（未注册自动注册）、密码登录、账号找回与密码重置、协议/隐私查看
- 基于 Keychain + `SessionManager` 的持久化登录态与退出登录
- 会话列表实时刷新、最近消息排序、持久化未读数与 Tab 红点
- 聊天消息气泡、历史消息加载、实时 WebSocket 推送去重与远端发送
- 联系人并行加载、下拉刷新、失败重试与好友状态实时同步
- 按用户名防抖搜索用户、发送好友申请并防止重复提交
- 好友申请收件箱、待处理数量提示以及同意/拒绝操作
- 纯 SwiftUI 深浅色模式适配，Debug 模式支持设置页动态切换服务环境

## 技术栈

| 类型 | 技术 | 用途 |
| --- | --- | --- |
| 语言 | Swift | Swift Concurrency & Observation |
| UI | SwiftUI | 纯声明式界面、动画、触觉反馈与响应式导航 |
| 状态驱动 | Observation (`@Observable`) | ViewModel 响应式状态绑定 |
| 网络 | Alamofire 5.12.2 | HTTP 请求、校验与 DTO `async/await` 解码 |
| 实时通信 | URLSessionWebSocketTask | 消息推送、心跳与指数退避重连 |
| 安全存储 | Keychain Services | 登录访问令牌安全存储 |
| 架构 | Clean Architecture + MVVM | Domain / Data / Presentation 严格分层与工厂式 DI |
| 测试 | Swift Testing (`XinChatTests`) | 分层单元测试覆盖 Domain / Data / ViewModels |
| 依赖管理 | Swift Package Manager | 第三方依赖集成 |

## 架构设计

```text
   View (SwiftUI)
        │  用户意图 / @Observable 状态绑定
        ▼
    ViewModel ──────▶ Router (NavigationStack / Sheet)
        │
        ▼
  Domain Interfaces (Repository / Session / Realtime Protocols)
        ▲
        │  实现 & DTO -> Domain Entity 映射
   Data Layer (Repositories / Network / Realtime / Storage / DTOs)
```

## 项目目录

```text
XinChat/
├── App/
│   ├── Config/AppEnvironment.swift          # 多环境配置 (Dev/Stag/Prod)
│   ├── DI/AppContainer.swift                # 组合根与场景装配工厂
│   └── XinChatApp.swift                     # SwiftUI @main 入口
├── Domain/                                  # 纯领域层（零 UI/网络实现依赖）
│   ├── Entities/                            # AuthEntities, ChatEntities
│   ├── Interfaces/                          # Repository / Session / Realtime 协议
│   └── Utils/                               # EmailValidator, TimeParser
├── Data/                                    # 数据实现层
│   ├── DTOs/                                # AuthDTOs, ChatDTOs（含领域映射）
│   ├── Network/                             # APIEndpoint, AuthAPI, ChatAPI, NetworkClient, NetworkError
│   ├── Realtime/                            # ChatRealtimeClient
│   ├── Repositories/                        # AuthRepository, ChatRepository
│   └── Storage/                             # KeychainStore, SessionManager
├── Presentation/                            # 表现层
│   ├── DesignSystem/                        # Theme, Components, Extensions
│   └── Feature/                             # Root, Auth, MainTab, Chat, Contacts, Profile
│       └── <Feature>/                       # Models / Navigation / ViewModels / Views
└── Resources/                               # Assets.xcassets, Info.plist
XinChatTests/                                # 镜像分层的单元测试套件 (Domain / Data / Presentation / Mocks)
```

## 运行与测试

1. 使用 Xcode 打开 `XinChat.xcodeproj`。
2. 等待 Swift Package Manager 自动解析 Alamofire。
3. 选择模拟器或真机运行 `XinChat` Scheme。

命令行构建与测试示例：

```bash
# 构建
xcodebuild \
  -project XinChat.xcodeproj \
  -scheme XinChat \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO \
  build

# 运行单元测试
xcodebuild \
  -project XinChat.xcodeproj \
  -scheme XinChat \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=27.2' \
  test
```

## License

本项目基于 [MIT License](LICENSE) 开源。
