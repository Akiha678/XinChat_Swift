<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  一个使用纯 SwiftUI 与简单 MVVM 架构构建的 iOS 即时通讯应用项目。

  [English](README_EN.md) · 简体中文
</div>

## 项目简介

XinChat 是一个持续开发中的开源 iOS 通讯应用。项目采用轻量、直观的 **简单 MVVM + SwiftUI** 架构：`Models`（纯数据模型）/ `Services`（接口、DTO 映射、网络、WebSocket 与本地安全存储）/ `ViewModels`（页面状态与业务逻辑）/ `Views`（SwiftUI 界面与 `DesignSystem` 组件）各司其职，通过 `AppContainer` 统一创建服务并注入 ViewModel，零 `UIKit` 依赖。

> 不强制拆分 Domain / Data / Presentation 三层，DTO 直接与对应 Service 放在同一文件内完成模型映射，适合中小型项目快速上手与迭代。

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
| 架构 | 简单 MVVM | Model / Service / ViewModel / View 四层轻量划分，DTO 随 Service 维护 |
| 测试 | Swift Testing (`XinChatTests`) | 单元测试覆盖 Services / Utils / ViewModels |
| 依赖管理 | Swift Package Manager | 第三方依赖集成 |

## 架构设计

```text
   View (SwiftUI)
        │  用户意图 / @Observable 状态绑定
        ▼
    ViewModel ──────▶ Router (NavigationStack / Sheet)
        │
        ▼
  Service Protocol (Auth / Chat / Session / Realtime)
        ▲
        │  实现 & DTO -> Model 映射
  Service (Service + API + NetworkClient + Realtime + Keychain/Session)
```

## 项目目录

```text
XinChat/
├── App/
│   ├── AppEnvironment.swift                 # 多环境配置 (Dev/Stag/Prod，读取 Config/Info-*.plist)
│   ├── AppContainer.swift                   # 组合根：创建 Service 与 ViewModel 工厂
│   └── XinChatApp.swift                     # SwiftUI @main 入口
├── Models/                                  # 纯数据模型 (struct / enum)
│   ├── AuthModels.swift                     # 登录模式、登录用户与会话
│   ├── ChatModels.swift                     # 联系人、好友申请、会话、消息及展示模型
│   ├── ContactsModels.swift                 # 联系人/好友申请页面模型
│   ├── ProfileModels.swift                  # 个人中心模型
│   └── PolicyType.swift                     # 协议类型
├── Services/                                # 网络、实时通信与本地存储
│   ├── APIEndpoint.swift                    # 接口路径枚举
│   ├── AuthAPI.swift / ChatAPI.swift / UserAPI.swift
│   ├── APIResponse.swift                    # NetworkResponse / PageData / MsgResponse 等通用响应
│   ├── NetworkClient.swift / NetworkError.swift
│   ├── AuthService.swift                    # 含私有 DTO 与 toModel() 映射
│   ├── ChatService.swift                    # 含联系人/消息 DTO 与 toModel() 映射
│   ├── ChatRealtimeClient.swift             # WebSocket 推送、心跳与重连
│   ├── KeychainStore.swift
│   ├── SessionManager.swift                 # 登录态持久化
│   └── *Protocol.swift                      # Service / Session / Realtime 协议
├── ViewModels/                              # 页面状态与业务逻辑 (@Observable)
│   ├── AppRootViewModel.swift / MainTabViewModel.swift
│   └── Auth/ · Chat/ · Contacts/ · Profile/
├── Views/                                   # SwiftUI 视图
│   ├── AppRootView.swift
│   ├── Auth/ · MainTab/ · Chat/ · Contacts/ · Profile/
│   └── DesignSystem/                        # Theme, Components, Extensions
├── Utils/                                   # EmailValidator, TimeParser, CountdownTimer,
│                                            # LoadState, BadgeFormatter, 错误文案等
└── Resources/                               # Assets.xcassets
Config/                                      # Info-Debug.plist / Info-Release.plist（按构建配置区分）
XinChatTests/                                # 单元测试套件 (Services / Utils / ViewModels / Mocks)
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
