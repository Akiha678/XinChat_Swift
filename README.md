<div align="center">
  <img src="docs/images/xinchat_logo.png" width="120" alt="XinChat Logo" />

  # XinChat Swift

  一个使用纯 SwiftUI 与简单 MVVM 架构构建的 iOS 即时通讯应用项目。

  [English](README_EN.md) · 简体中文
</div>

## 项目简介

XinChat 是一个持续开发中的开源 iOS 通讯应用。项目采用轻量、直观的 **简单 MVVM + SwiftUI** 架构：`Core/Network`（网络客户端与通用响应包装）、`Core/Services/<Domain>`（按业务域划分的接口定义、服务与实时通信）、`Core/Session` / `Core/Storage`（登录态管理与 Keychain 安全存储）、`Feature/<Module>` 下的 `Model`（数据模型）/ `Navigation`（路由与导航）/ `ViewModel`（页面状态与业务逻辑）/ `View`（SwiftUI 界面）、`Core/Ui`（`DesignSystem` 组件）各司其职，通过 `AppContainer` 统一创建服务并注入 ViewModel，零 `UIKit` 依赖。

> 不拆分 DTO、Domain、Data 等额外层次：Model 直接遵循 `Decodable`，由 Service 解码服务端 JSON，保持简单 MVVM + SwiftUI，适合中小型项目快速上手与迭代。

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
- 个人中心进入时拉取最新用户资料并同步本地会话
- 会话列表实时刷新、最近消息排序、持久化未读数与 Tab 红点
- 聊天消息气泡、历史消息加载、实时 WebSocket 推送去重与远端发送
- 联系人并行加载、下拉刷新、失败重试与好友状态实时同步
- 按用户名防抖搜索用户、发送好友申请并防止重复提交
- 好友申请收件箱、待处理数量提示以及同意/拒绝操作
- 纯 SwiftUI 深浅色模式适配，Debug 模式支持在设置页切换服务环境（切换后自动退出登录），Release 锁定生产环境

## 技术栈

| 类型 | 技术 | 用途 |
| --- | --- | --- |
| 语言 | Swift | Swift Concurrency & Observation |
| UI | SwiftUI | 纯声明式界面、动画、触觉反馈与响应式导航 |
| 状态驱动 | Observation (`@Observable`) | ViewModel 响应式状态绑定 |
| 网络 | Alamofire 5.12.2 | HTTP 请求、校验与模型 `async/await` 解码 |
| 实时通信 | URLSessionWebSocketTask | 消息推送、心跳与指数退避重连 |
| 安全存储 | Keychain Services | 登录访问令牌安全存储 |
| 架构 | 简单 MVVM | Model / Service / ViewModel / View 四层轻量划分，Model 直接解码服务端 JSON |
| 测试 | Swift Testing (`XinChatTests`) | 单元测试覆盖 Network / Services / Models / Utils / ViewModels / Dialog |
| 热重载 | Inject 1.6.0 | Debug 模拟器下修改 SwiftUI 视图即时刷新（Release 为空实现） |
| 依赖管理 | Swift Package Manager | 第三方依赖集成 |

## 架构设计

```text
   View (SwiftUI)
        │  用户意图 / @Observable 状态绑定
        ▼
    ViewModel ──────▶ Router (AuthRouter / MainTabRoute)
        │
        ▼
  Core/Services/<Domain>（AuthService / ChatService / ContactService / ProfileService）
        │
        ▼
  Core/Network（NetworkClient · APIEndpoint · APIResponse · NetworkError）
  Core/Session（SessionManager）── Core/Storage（KeychainStore）
```

> 项目不使用 Protocol 抽象：各层直接依赖具体类型，由 `AppContainer` 统一创建并注入；单元测试通过继承替身（`Mock*` / `Spy*` 子类）与 `URLProtocol` 测试桩隔离网络，没有独立的 Domain / Data / DTO 层。

## 项目目录

```text
XinChat/
├── App/                                     # 应用入口与依赖装配
│   ├── XinChatApp.swift                     # SwiftUI @main 入口
│   ├── AppContainer.swift                   # 组合根：创建 Service 与 ViewModel 工厂
│   ├── AppRootView.swift                    # 根协调视图（认证流程 / 主 Tab 切换）
│   └── AppEnvironment.swift                 # 多环境配置（Dev/Stag/Prod，读取 Config/Info-*.plist）
├── Core/                                    # 跨模块共享的基础设施
│   ├── Network/                             # 网络基础设施（业务层不直接依赖第三方网络库）
│   │   └── HTTP/                            # HTTP 组件（WebSocket 后续置于同级目录）
│   │       ├── NetworkClient.swift          # Alamofire 封装（含 requestData / requestMessage 等便捷方法）
│   │       ├── APIEndpoint.swift            # 请求描述结构（path / method / parameters / headers / 鉴权）
│   │       ├── HTTPMethod.swift             # 自有 HTTP 方法枚举（隔离 Alamofire）
│   │       ├── APIResponse.swift            # NetworkResponse / PageData / PageMeta 通用响应包装
│   │       ├── NetworkError.swift           # 统一网络错误与用户文案
│   │       └── NetworkLogger.swift          # DEBUG 请求日志（不记录令牌与请求体）
│   ├── Storage/                             # 本地持久化
│   │   └── KeychainStore.swift              # 访问令牌 Keychain 安全存储
│   ├── Session/                             # 登录态管理
│   │   └── SessionManager.swift             # 会话持久化与 @Observable 登录状态
│   ├── Services/                            # 业务域接口服务（API 定义 + Service，直接解码为 Model）
│   │   ├── Auth/                            # AuthAPI / AuthService
│   │   ├── Chat/                            # ChatAPI / ChatService / ChatRealtimeClient
│   │   ├── Contact/                         # ContactAPI / ContactService
│   │   └── Profile/                         # ProfileAPI（UserAPI）/ ProfileService
│   ├── Ui/                                  # 设计系统组件（Theme / Button / Dialog / Toast ...）
│   └── Util/                                # EmailValidator, TimeParser, CountdownTimer,
│                                            # LoadState, BadgeFormatter, 错误文案等
├── Feature/                                 # 按业务功能划分的页面模块（Model / Navigation / View / ViewModel）
│   ├── Auth/                                # 登录、验证码、找回密码
│   ├── Chat/                                # 会话列表、聊天详情
│   ├── Contact/                             # 联系人、添加好友、好友申请
│   ├── Main/                                # MainTabView、MainTabRoute、AppRootViewModel
│   └── Profile/                             # 个人中心、设置
└── Resources/                               # Assets.xcassets
Config/                                      # Info-Debug.plist / Info-Release.plist（按构建配置区分）
XinChatTests/                                # 单元测试套件（Core/Ui · Models · Network · Services · Utils · ViewModels · Mocks）
```

## 运行与测试

1. 使用 Xcode 打开 `XinChat.xcodeproj`。
2. 等待 Swift Package Manager 自动解析 Alamofire 与 Inject。
3. 选择模拟器或真机运行 `XinChat` Scheme。

> Debug 模拟器构建已接入 Inject 热重载：安装并启动 [InjectionIII](https://github.com/johnno1962/InjectionIII) 后，修改页面视图代码即可即时刷新；Release 构建中相关调用为空实现，无需手动移除。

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
  -destination 'platform=iOS Simulator,name=iPhone 17e' \
  test
```

## License

本项目基于 [MIT License](LICENSE) 开源。
