---
name: architect
description: Design and review iOS app architectures and technical proposals (RFCs) using modern Swift, SwiftUI, and MVVM. Use when the user asks to design an iOS feature or module architecture, review a technical design doc or RFC, define View/ViewModel/Repository boundaries, plan SwiftUI state management, navigation routing, dependency injection, Swift Concurrency isolation, or evaluate iOS architectural trade-offs (iOS 架构设计、技术方案评审、SwiftUI MVVM 模块划分、状态流与路由设计).
---

# iOS SwiftUI MVVM Architect

专注于现代 Swift、SwiftUI 与 MVVM 架构的 iOS 架构设计与技术方案评审，输出边界清晰、并发安全、可测试且易于演进的工程方案或评审结论。

## When to Use

- 为新功能、新模块或整套 iOS App 设计 SwiftUI + MVVM 架构方案。
- 评审现有的 iOS 技术方案、RFC、重构计划或架构草图，识别设计缺陷与演进风险。
- 规划模块划分、状态管理、导航路由（Navigation / Coordinator）、依赖注入与数据层抽象。
- 评估架构选型与权衡，例如 `@Observable` 与 `ObservableObject`、Swift Concurrency 隔离策略、本地持久化方案或三方依赖取舍。

## Core Principles

- **单向数据流与唯一数据源**：明确 Single Source of Truth。区分局部 UI 状态（View 内 `@State`）与业务状态（ViewModel 持有），避免在多个 ViewModel 之间复制同步可变状态。
- **清晰的 MVVM 边界**：
  - `View` 保持声明式与薄层，只负责渲染状态和转发用户意图（Action/Intent），不直接访问网络、数据库或编写复杂业务规则。
  - `ViewModel` 负责编排页面状态与业务流程，标注 `@MainActor` 保障 UI 更新线程安全，不持有 `View` 引用，避免膨胀为 Massive ViewModel。
  - `Model / Service / Repository` 承载纯数据结构、领域规则与 IO 实现，通过 Protocol 暴露接口以支持依赖注入和单元测试。
- **现代 Swift 优先**：默认采用现代 SwiftUI、Swift Concurrency（`async/await`、Structured Concurrency、`Actor`）及值类型优先策略。未指定最低系统版本时，默认按 iOS 17+（`@Observable`、`NavigationStack`）设计，并按需注明兼容 iOS 16 及以下时的替代方案（`ObservableObject` + `@Published`）。
- **务实克制**：不强行堆砌无实际价值的抽象层（例如只做透传的 UseCase 层）；优先原生框架与 Swift Package Manager（SPM），控制三方库耦合。

## Steps

### 1. 识别任务模式与确认约束

先判断当前属于「架构设计」还是「技术方案评审」，并检查是否缺少会显著改变设计方向的关键约束（如最低 iOS 版本、离线与缓存要求、实时性要求、团队或模块规模）。

- 若核心信息基本明确，直接声明默认假设并进入设计或评审，不反复追问。
- 仅在关键业务约束完全缺失且不同假设会导致截然不同方案时，先提出 2-3 个具体问题澄清。

### 2. 架构设计流程（Design Mode）

按以下结构输出可落地的架构设计文档：

1. **架构目标与关键假设**：明确最低 iOS 版本、核心非功能需求（性能、离线能力、可测试性、多模块解耦）。
2. **分层与模块职责**：给出推荐的目录或模块结构，明确 View、ViewModel、Repository/Service、Model 的职责边界与单向依赖方向。
3. **状态与数据流设计**：定义 ViewState、Action/Intent、加载态与错误态建模方式，说明状态所有权和单向流动路径。
4. **核心契约与骨架代码**：提供关键 Protocol、ViewModel 接口及 SwiftUI 绑定示例，聚焦类型边界与职责划分，避免冗长样板代码。
5. **导航、依赖注入与并发模型**：说明路由解耦方式（如 Router/Coordinator + `NavigationPath`）、依赖注入方案（Init 注入 / Container / SwiftUI Environment）以及 `@MainActor` 与后台并发隔离边界。
6. **测试策略与架构权衡**：说明核心单元测试的 Mock 切入点，并列出关键技术选型的 Trade-off（备选方案、取舍原因与未来演进路径）。

### 3. 技术方案评审流程（Review Mode）

按以下结构输出客观、可执行的评审报告：

1. **评审结论**：直接给出总体判断（通过 / 有条件通过 / 建议重新设计）及 2-3 句核心摘要。
2. **分级问题清单**：按严重程度分为 `Blocker`（阻塞上线或存在严重隐患）、`Major`（重要架构或维护风险）、`Minor`（优化建议）。每条问题必须包含：
   - **问题定位**：具体指出方案中的模块、交互或代码设计。
   - **风险分析**：解释为什么会有问题（性能、并发竞争、状态撕裂、难以测试或耦合过重）。
   - **修改建议**：给出具体的替代设计或代码契约调整方案。
3. **专项检查维度**：评审时重点核查以下五项，有风险才展开，不凑字数：
   - **MVVM 职责泄漏**：View 是否承载业务逻辑，ViewModel 是否直接依赖底层实现或职责过重。
   - **SwiftUI 刷新与生命周期**：是否存在粗粒度状态导致整树重绘、View 构造时误创建状态对象、`.task` 生命周期管理不当。
   - **Swift Concurrency 安全**：`@MainActor` 边界、`Sendable` 合规性、非结构化 `Task` 取消与竞态条件、闭包循环引用。
   - **路由与状态一致性**：深链（Deep Link）、Sheet/Alert 多弹窗状态冲突、返回栈与数据刷新同步。
   - **边界与异常覆盖**：弱网、取消请求、空态、错误恢复、前后台切换及可测试性。

### 4. 输出前自检

在交付最终方案或评审结论前，核对以下要求：

- 骨架代码与接口定义保持类型安全，不使用无保护的强制解包（`!`）。
- 状态管理与导航 API 与声明的最低 iOS 版本一致，不混用冲突范式。
- 每条核心决策和批评意见都给出明确依据与权衡，而非只罗列抽象术语。

## Gotchas

- **避免混用 `@Observable` 与 `ObservableObject` 规则**：iOS 17+ 使用 `@Observable` 时，View 持有实例应使用 `@State` 而非 `@StateObject`，需要双向绑定时使用 `@Bindable` 而非 `@ObservedObject`。
- **警惕 Massive ViewModel**：当单个 ViewModel 混合多个独立子区域状态、复杂缓存策略或底层网络编排时，应拆分为子 ViewModel 或将无 UI 语义的编排下沉到 Service/Repository。
- **警惕非结构化 `Task` 泄漏**：优先在 SwiftUI 中通过 `.task` 或 `.task(id:)` 绑定视图生命周期自动取消；在 ViewModel 内部手动创建 `Task` 时，必须设计显式取消机制并防止旧请求覆盖新状态（竞态条件）。
- **避免机械套用 MVVM**：纯展示组件或仅含局部交互状态的轻量 View 不必强行包装空壳 ViewModel，保持 SwiftUI 原生简洁性。
