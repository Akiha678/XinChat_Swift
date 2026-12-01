<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  一个使用 Swift、SwiftUI 与 VIPER 架构构建的通讯应用项目。

  [English](README_EN.md) · 简体中文
</div>

## 项目简介

XinChat 是一个持续开发中的开源 iOS 通讯应用示例。项目采用主流企业级 **VIPER + SwiftUI** 分层架构：以 View / Interactor / Presenter / Entity / Router 严格隔离界面渲染、业务逻辑、展示状态与导航流转，结合 Domain/Data Repository 隔离数据来源，并通过 Composition Root 完成依赖注入与模块组装。

当前版本提供邮箱验证码/密码登录、密码找回、协议查看、消息列表、单聊详情、远端联系人、添加好友、好友申请收件箱以及个人中心设置等完整业务模块。

> 如果这个项目对你有帮助，欢迎点亮 Star。反馈和改进建议也非常欢迎。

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
- 基于 Keychain + SessionManager 的持久化登录态与退出登录
- 会话列表实时刷新、最近消息排序、持久化未读数与 Tab 红点
- 聊天消息气泡、历史消息加载、实时 WebSocket 推送去重与远端发送
- 联系人并行加载、下拉刷新、失败重试与好友状态实时同步
- 按用户名防抖搜索用户、发送好友申请并防止重复提交
- 好友申请收件箱、待处理数量提示以及同意/拒绝操作
- 从消息或联系人进入聊天详情，并自动隐藏底部 TabBar
- 浅色与深色模式适配，Debug 模式支持设置页动态切换服务环境

## 技术栈

| 类型 | 技术 | 用途 |
| --- | --- | --- |
| 语言 | Swift | 业务与界面开发（Swift Concurrency） |
| UI | SwiftUI | 声明式界面与响应式导航 |
| 响应式状态 | Observation (`@Observable`) | Presenter 状态驱动 |
| 网络 | Alamofire 5.12.0 | HTTP 请求、校验与 `async/await` 解码 |
| 实时通信 | URLSessionWebSocketTask | 消息推送、心跳与指数退避重连 |
| 安全存储 | Keychain Services | 登录访问令牌安全存储 |
| 架构 | VIPER + Clean Repository | 业务分层、路由解耦与可测试性 |
| 测试 | Swift Testing (`XinChatTests`) | Presenter / Interactor / Repository 单元测试 |
| 依赖管理 | Swift Package Manager | 第三方依赖集成 |

## 架构设计

每个业务模块遵循标准 VIPER 契约（`Contract` / `Entity` / `Interactor` / `Presenter` / `Router` / `Builder` / `View`），依赖方向严格面向协议：

```text
   View (SwiftUI)
        │  用户意图 / 状态绑定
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

- `AppContainer`：应用组合根（Composition Root），创建并持有 `SessionManager`、`NetworkClient`、Repositories 与 `ChatRealtimeClient`。
- `AppRoot`：根 VIPER 模块，根据认证状态协调 `AuthFlowView` 与 `MainTabView` 切换并管理 WebSocket 生命周期。
- `View`：纯 SwiftUI 声明式视图，仅通过协议观察 Presenter 并转发交互意图。
- `Presenter`：负责状态编排、领域实体到展示模型的映射、以及协调 Router 跳转。
- `Interactor`：纯业务逻辑与用例编排，不依赖 SwiftUI/UIKit。
- `Router & Navigator`：负责类型安全的路由跳转与模态展示。
- `Builder`：负责完成模块内 VIPER 各角色装配与依赖注入。

## 项目目录

```text
XinChat/
├── App/                                   # 应用启动、依赖容器与根场景
│   ├── XinChatApp.swift                   # SwiftUI @main 入口
│   ├── AppContainer.swift                 # 依赖注入组合根
│   ├── Assets.xcassets                    # 应用图标与静态资源
│   └── Root/                              # 根路由 VIPER 模块 (Auth / MainTab 切换)
├── Core/                                  # 基础设施与领域共享层
│   ├── Config/AppEnvironment.swift        # 多环境配置 (Dev/Stag/Prod)
│   ├── Session/                           # KeychainStore 与 SessionManager
│   ├── Network/                           # APIEndpoint、AuthAPI、ChatAPI、NetworkClient
│   ├── Realtime/                          # WebSocket 实时通信客户端
│   ├── Domain/                            # 领域实体 (Entities) 与仓库协议 (Repositories)
│   ├── Data/                              # 仓库具体实现 (AuthRepository / ChatRepository)
│   └── DesignSystem/                      # 统一视觉令牌与 SwiftUI 通用组件
└── Features/                              # 业务特性层 (标准 VIPER 模块)
    ├── MainTab/                           # 主界面三栏 Tab 容器与导航协调器
    ├── Auth/                              # 认证流程 (Login / PasswordInput / VerifyCodeInput / ResetPassword / Policy)
    ├── Chat/                              # 聊天模块 (ConversationList / ChatDetail)
    ├── Contacts/                          # 通讯录模块 (ContactsList / AddFriend / FriendRequests)
    └── Profile/                           # 个人中心与环境设置
XinChatTests/                              # 单元测试套件 (Swift Testing)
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
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO \
  test
```

## License

本项目基于 [MIT License](LICENSE) 开源。
