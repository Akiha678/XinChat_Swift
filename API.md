# XinChat Swift 接口文档

本文档是 XinChat iOS 客户端（`XinChat_Swift`）的接口契约说明，与服务端 `XinChat_SpringBoot/docs/API.md` 及客户端 `Core/Network`、`Core/Services`（`NetworkClient` / `AuthService` / `ChatService` / `ContactService` / `ProfileService` 等，直接解码为 Model）实现保持同步。

- 最后同步：2026-12-20
- 服务端默认端口：`8080`
- 适用客户端：XinChat iOS（SwiftUI + Observation + Alamofire 5.12.2）

---

## 1. 基础约定

### 1.1 环境与地址配置

客户端不再硬编码服务器地址，所有环境地址通过按构建配置区分的 Info.plist 读取：

| 构建配置 | 配置文件 | ATS 策略 | 地址 Key |
| --- | --- | --- | --- |
| Debug | `Config/Info-Debug.plist` | 仅 Debug 允许 HTTP（`NSAllowsArbitraryLoads = true`） | `XinChatBaseURLDev` / `XinChatBaseURLStag` / `XinChatBaseURLProd` |
| Release | `Config/Info-Release.plist` | 不配置任何 ATS 放宽，保持系统默认（仅 HTTPS） | `XinChatBaseURLProd`（必须 `https://`） |

- Debug 构建可在「我的 → 设置 → 服务器环境」切换 Dev / Stag / Prod，切换后自动退出登录并断开 WebSocket。
- Release 构建强制锁定 `prod`，且 `AppEnvironment` 会校验 `XinChatBaseURLProd` 必须为 HTTPS。
- WebSocket 地址由当前 REST Base URL 推导：`https → wss`、`http → ws`，路径固定 `/ws/chat`。
- 发布前必须将 `Config/Info-Release.plist` 中的 `https://api.xinchat.example.com` 替换为真实生产域名。

### 1.2 鉴权

- 除注册、登录、验证码接口外，所有接口都需要请求头：
  ```http
  Authorization: Bearer <accessToken>
  ```
- 服务端不再接受裸 token；客户端 `NetworkClient` 统一添加 `Bearer` 前缀。
- 访问令牌为服务端签发的高熵不透明令牌，默认 7 天有效；客户端仅保存令牌的本地 Keychain，不解析令牌内容。
- 任意需要鉴权的接口返回 `401` 时，`NetworkClient` 会触发全局 `onUnauthorized`，`AppRootViewModel` 清理本地会话并回到登录页。
- 退出登录时客户端先清理本地会话，同时异步调用 `POST /user/info/logoff` 通知服务端吊销当前令牌。

### 1.3 响应结构

服务端存在两种响应形态，客户端在 Service 层统一收敛：

**A. 裸响应（无包装）**

适用于 `/auth/login`、`/auth/register`、`/contact/*`：

```json
{
  "id": 101,
  "username": "alice",
  "displayName": "Alice",
  "email": "alice@example.com",
  "avatarColor": 1,
  "accessToken": "tok_...",
  "expiresAt": "2026-12-31T23:59:59Z"
}
```

**B. `NetworkResponse<T>` 包装**

适用于 `/auth/login/email`、验证码类接口、`/auth/updatePassword`、`/user/info/*`、`/chat/*`：

```json
{
  "data": {},
  "code": 1000,
  "message": "success"
}
```

客户端通过 `NetworkClientProtocol.requestData` / `requestMessage` 统一解包：`code` 为 `1000` 或 `200` 视为成功，否则抛出 `NetworkError.server(statusCode: code, message: message)`；`data` 缺失时抛出 `NetworkError.invalidResponse`。

**C. 错误响应**

- 错误使用真实 HTTP 状态码（`400/401/403/404/409/413/429/503` 等），不再统一返回 HTTP 200。
- `/auth`、`/chat`、`/user/info`、`/socket.io` 路径下的错误响应体为 `NetworkResponse.failure(status, message)`：
  ```json
  { "code": 401, "message": "登录状态无效或已过期" }
  ```
- 其他接口（如 `/contact/*`）错误响应体为 `ErrorResponse`，同样包含 `message` 字段；`NetworkClient` 统一读取 `message` 映射为 `NetworkError.server`。
- HTTP 2xx 但响应体解码失败时，客户端归类为 `NetworkError.invalidResponse`（不再误报为服务端状态码 200 错误）。

### 1.4 时间与字段格式

- 所有时间字段（`createdAt`、`lastMessageAt`、`createTime` 等）为 ISO8601 字符串，客户端 `TimeParser` 兼容带/不带毫秒。
- 用户 ID、会话 ID、消息 ID 均为整型（服务端 `Long`，客户端 `Int`）。
- 所有请求/响应字段使用 camelCase。

---

## 2. 认证模块 `/auth`

### 2.1 接口总览

| 方法 | 路径 | 鉴权 | 响应形态 | 客户端用途 |
| --- | --- | --- | --- | --- |
| POST | `/auth/login` | 否 | 裸 `LoginResponse` | 密码登录（用户名/邮箱） |
| POST | `/auth/login/emailCode` | 否 | `NetworkResponse<String>` | 发送邮箱登录验证码 |
| POST | `/auth/login/email` | 否 | `NetworkResponse<AuthResponse>` | 邮箱验证码登录 / 自动注册 |
| POST | `/auth/register/code` | 否 | `NetworkResponse<String>` | 发送注册验证码 |
| POST | `/auth/register` | 否 | 裸 `LoginResponse`（HTTP 201） | 注册 |
| POST | `/auth/password/code` | 否 | `NetworkResponse<String>` | 发送改密验证码 |
| POST | `/auth/updatePassword` | 否 | `NetworkResponse<Boolean>` | 提交新密码 |
| GET | `/auth/login/captcha` | 否 | `NetworkResponse<CaptchaResponse>` | 获取图形验证码 |
| POST | `/auth/login/captcha/verify` | 否 | `NetworkResponse<Boolean>` | 校验图形验证码 |

### 2.2 密码登录

`POST /auth/login`

请求体 `LoginRequest`：

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| username | string | 是 | 登录账号，支持用户名或邮箱，最长 120 字符 |
| password | string | 是 | 密码，最长 72 字符，不做首尾空白裁剪 |
| captchaId | string | 条件必填 | 触发登录风控（连续失败 3 次）后必填 |
| captchaCode | string | 条件必填 | 触发风控后必填 |

成功返回裸 `LoginResponse`：

```json
{
  "id": 101,
  "username": "alice",
  "displayName": "Alice",
  "email": "alice@example.com",
  "avatarColor": 1,
  "accessToken": "tok_...",
  "expiresAt": "2026-12-31T23:59:59Z"
}
```

失败场景：

| HTTP | code | message | 说明 |
| --- | --- | --- | --- |
| 401 | 401 | 用户名或密码错误 | 账号不存在或密码错误统一文案 |
| 400 | 400 | 请先完成图形验证码 | 连续失败 3 次后要求图形验证码 |
| 400 | 400 | 图形验证码错误 / 图形验证码已过期，请刷新 / 图形验证码错误次数过多，请刷新 | 图形验证码校验失败 |
| 429 | 429 | 登录尝试过于频繁，请 X 秒后再试 | 连续失败 5 次后临时锁定 15 分钟 |

### 2.3 发送邮箱登录验证码

`POST /auth/login/emailCode`（客户端兼容别名 `/auth/login/code`）

请求体：

```json
{ "email": "alice@example.com" }
```

- 成功返回 `NetworkResponse<String>`：
  - 已配置 SMTP：`data` 为 `"验证码已发送到邮箱"`；
  - 未配置 SMTP 且处于 `dev/test` 环境（`xinchat.auth.expose-code=true`）：`data` 直接返回 4 位数字验证码。
- 生产/默认环境未配置 SMTP 时 fail-closed：返回 `503 邮件服务暂不可用，请稍后重试`。
- 同一邮箱 60 秒冷却、24 小时最多 10 次；同一 IP 10 分钟最多 30 次；超限返回 `429`。
- 客户端仅在主接口返回 `404/405` 时回退到 `POST /auth/register/code`，断网、限流、取消等错误不会触发回退。

### 2.4 邮箱验证码登录

`POST /auth/login/email`

请求体：

```json
{ "email": "alice@example.com", "code": "5821" }
```

成功返回 `NetworkResponse<AuthResponse>`（服务端只返回令牌，不返回用户资料）：

```json
{
  "code": 1000,
  "message": "success",
  "data": {
    "token": "tok_...",
    "expire": 604800,
    "createdAt": 1727000000000
  }
}
```

客户端处理流程：

1. 解码 `AuthToken`（`token` / `expire` / `createdAt`），由 `expire` 计算绝对过期时间；
2. 使用刚签发的 `token` 作为 `accessTokenOverride` 调用 `GET /user/info/person` 解码 `AuthenticatedUser`；
3. 组装 `AuthenticatedSession`（`email` 缺失时用登录邮箱兜底，`avatarColor` 缺失时按服务端注册规则补算）；
4. 写入 Keychain / SessionManager 并连接 WebSocket。

失败场景：验证码错误/过期（400）、错误次数过多（400）、账号禁用（403）；`404/405` 时回退 `POST /auth/register` 自动注册路径。

### 2.5 注册

**发送注册验证码**：`POST /auth/register/code`

```json
{ "email": "alice@example.com" }
```

返回 `NetworkResponse<String>`；已注册邮箱返回 `409 该邮箱已被注册`。

**提交注册**：`POST /auth/register`（HTTP 201）

```json
{ "email": "alice@example.com", "code": "5821", "password": "your-password" }
```

返回裸 `LoginResponse`；用户名与昵称由服务端自动生成（用户名默认取邮箱，昵称取邮箱 @ 前缀）。

### 2.6 找回/修改密码

**发送改密验证码**：`POST /auth/password/code`

```json
{ "email": "alice@example.com" }
```

返回 `NetworkResponse<String>`；未注册邮箱 `400 该邮箱未注册`，禁用账号 `403 账号已被禁用`。

**提交新密码**：`POST /auth/updatePassword`

```json
{ "email": "alice@example.com", "code": "5821", "newPassword": "new-password" }
```

返回 `NetworkResponse<Boolean>`；成功后服务端吊销该用户全部会话，所有设备需重新登录。

### 2.7 图形验证码

**获取图形验证码**：`GET /auth/login/captcha`

返回 `NetworkResponse<CaptchaResponse>`：

```json
{
  "data": "data:image/png;base64,...",
  "captchaId": "3f9c8e2a-..."
}
```

**校验图形验证码**：`POST /auth/login/captcha/verify`

```json
{ "captchaId": "3f9c8e2a-...", "code": "A8X2" }
```

返回 `NetworkResponse<Boolean>`。5 分钟有效、一次性原子消费；连续输错 5 次作废。

> 登录风控说明：账号连续失败 3 次后，密码登录请求必须携带 `captchaId` + `captchaCode`，否则返回 `400 请先完成图形验证码`；连续失败 5 次后临时锁定 15 分钟（429）。客户端当前在密码登录错误弹窗中透传服务端提示，图形验证码输入界面尚未接入（列入后续迭代）。

---

## 3. 用户资料与登录态 `/user/info`

| 方法 | 路径 | 鉴权 | 响应形态 | 说明 |
| --- | --- | --- | --- | --- |
| GET | `/user/info/person` | 是 | `NetworkResponse<UserResponse>` | 查询当前用户资料 |
| POST | `/user/info/logoff` | 是 | `NetworkResponse<Boolean>` | 吊销当前令牌 |
| POST | `/user/info/logoffAll` | 是 | `NetworkResponse<Boolean>` | 吊销当前用户全部会话 |

`UserResponse` 字段：

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | int | 用户 ID |
| unionid | string | 用户名 |
| nickName | string | 昵称 |
| avatarUrl | string | 头像 URL，未设置时为空 |
| phone | string | 手机号，未绑定时为空 |
| email | string | 邮箱 |
| avatarColor | int | 默认头像色值（0-7） |
| gender | int | 性别（当前固定 0） |
| status | int | 1 启用 / 0 禁用 |
| loginType | string | 当前固定 `"0"` |
| createTime / updateTime | string | ISO8601 时间 |

> 服务端不返回 `password` 等敏感字段。

---

## 4. 联系人与好友 `/contact`

`/contact/*` 成功响应均为**裸 JSON**（不使用 `NetworkResponse` 包装），错误响应为 `ErrorResponse` 且使用真实 HTTP 状态码。

### 4.1 接口总览

| 方法 | 路径 | 说明 | 成功响应 |
| --- | --- | --- | --- |
| GET | `/contact/friends` | 我的好友列表 | `[UserSummaryResponse]` |
| GET | `/contact/users/search?username=<keyword>` | 搜索可添加用户 | `[UserSummaryResponse]` |
| POST | `/contact/friend-requests` | 发送好友申请 | `FriendRequestResponse`（HTTP 201） |
| GET | `/contact/friend-requests/incoming` | 收到的好友申请 | `[FriendRequestResponse]` |
| POST | `/contact/friend-requests/{requestId}/accept` | 同意好友申请 | `FriendRequestResponse` |
| POST | `/contact/friend-requests/{requestId}/reject` | 拒绝好友申请 | `FriendRequestResponse` |

`UserSummaryResponse`：`id`、`name`、`username`、`email`、`avatarColor`、`avatarUrl`。

`FriendRequestResponse`：`id`、`requester`、`addressee`、`status`（`PENDING`/`ACCEPTED`/`REJECTED`）、`message`、`createdAt`。

### 4.2 发送好友申请请求体

`POST /contact/friend-requests`

```json
{ "addresseeId": 202, "message": "你好，我想添加你为好友" }
```

客户端 `FriendRequestReceipt` 仅解码其中的 `id`，忽略其余字段。

---

## 5. 聊天模块 `/chat`

`/chat/*` 成功响应统一为 `NetworkResponse<T>` 包装，错误响应为同包装的真实 HTTP 状态码。

### 5.1 接口总览

| 方法 | 路径 | 请求 | 成功响应 `data` |
| --- | --- | --- | --- |
| GET | `/chat/session` | 无 | `[ConversationResponse]` |
| POST | `/chat/conversation` | `{ "friendId": 202 }` | `ConversationResponse` |
| POST | `/chat/message/page` | `{ "sessionId": 7, "page": 1, "size": 50 }` | `PageData<MsgResponse>` |
| POST | `/chat/session/{sessionId}/message` | `{ "content": "Hello" }` | `MsgResponse` |
| POST | `/chat/message/read` | `{ "ids": [101, 102] }` | `Boolean` |

### 5.2 ConversationResponse

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| id | int | 会话 ID |
| peerId | int | 对端用户 ID |
| name | string | 会话展示名 |
| preview | string | 最近一条消息预览 |
| lastMessageAt | string? | 最近消息时间（ISO8601） |
| unreadCount | int | 未读数 |
| colorSeed | int | 头像色值种子 |
| avatarUrl | string? | 会话头像，当前为空串 |

### 5.3 分页消息

`POST /chat/message/page` 返回 `NetworkResponse<PageData<MsgResponse>>`：

```json
{
  "code": 1000,
  "message": "success",
  "data": {
    "list": [
      {
        "id": 101,
        "userId": 101,
        "sessionId": 7,
        "status": 1,
        "nickName": "Alice",
        "avatarUrl": "",
        "createTime": "2026-12-20T10:00:00Z",
        "content": { "type": "text", "data": "Hello" },
        "type": 0,
        "updateTime": "2026-12-20T10:00:00Z"
      }
    ],
    "pagination": { "total": 1, "size": 50, "page": 1 }
  }
}
```

`MsgResponse` 字段与客户端 `ChatMessage` 映射：

| 服务端字段 | 客户端字段 | 说明 |
| --- | --- | --- |
| id | id | 消息 ID |
| userId | senderId | 发送者用户 ID |
| sessionId | conversationId | 会话 ID |
| content.data | content | 文本内容 |
| content.type | type | 消息类型（当前 `text`） |
| createTime | createdAt | 创建时间 |

> 分页结果按时间倒序（最新在前），客户端 `ChatDetailViewModel` 合并时按消息 ID 升序展示。`type`（消息方向）与 `status`（已读状态）由服务端按查看者计算，客户端当前以 `senderId == currentUserID` 判断消息方向。

### 5.4 发送消息

`POST /chat/session/{sessionId}/message`

```json
{ "content": "Hello" }
```

返回 `NetworkResponse<MsgResponse>`；客户端支持乐观发送（本地临时负数 ID）、失败状态与重试，收到 WebSocket `message.created` 后按消息 ID 去重合并。

### 5.5 标记已读

`POST /chat/message/read`

```json
{ "ids": [101] }
```

- `ids` 必须是**消息 ID 列表**（不是会话 ID）；服务端按消息 ID 查找所属会话并推进当前用户已读游标。
- 返回 `NetworkResponse<Boolean>`。
- 客户端 `ChatDetailViewModel` 在加载消息或收到新消息时，取当前最新消息 ID 上报；失败不阻断消息展示，下次触发时重试。

---

## 6. 实时通道 WebSocket `/ws/chat`

- 地址：由当前环境 Base URL 推导，如 `ws://host:8080/ws/chat` 或 `wss://host/ws/chat`。
- 握手请求头：`Authorization: Bearer <accessToken>`；握手超时 15 秒。
- 仅服务端推送事件，客户端发消息继续走 REST `POST /chat/session/{sessionId}/message`。
- 重连策略：断线/心跳失败后指数退避重连（1s 起，最大 30s）；心跳间隔 20 秒；握手返回 `401/403` 时停止重连并广播 `.unauthorized`，客户端退出登录。
- 客户端通过 `ChatRealtimeClientProtocol.observe` 注册观察者，`notify` 使用观察者快照分发，允许回调内安全移除订阅。

### 6.1 事件信封

```json
{ "type": "message.created", "data": { ... } }
```

| type | data | 客户端事件 |
| --- | --- | --- |
| `message.created` | `ChatMessageResponse`（见下） | `.messageCreated(ChatMessage)` |
| `friendship.accepted` | `{ "conversationId": 1 }` | `.friendshipChanged` |
| `friend.request.changed` | `{ "requestId": 10 }` | `.friendshipChanged` |
| `conversation.read` | `{ "conversationId": 1 }` | `.conversationRead` |

`message.created` 的 `data` 为 `ChatMessageResponse`（与 REST `MsgResponse` 不同，`content` 是字符串）：

```json
{
  "id": 101,
  "conversationId": 7,
  "senderId": 101,
  "content": "Hello",
  "type": "TEXT",
  "createdAt": "2026-12-20T10:00:00Z"
}
```

客户端收到 `.friendshipChanged` 会刷新会话列表、联系人和好友申请收件箱；收到 `.conversationRead` / `.messageCreated` 会刷新会话列表；聊天详情页只处理当前会话的 `.messageCreated` 并触发已读上报。

---

## 7. 客户端错误映射

`NetworkError` 遵循领域层 `UserFacingError`，所有 ViewModel 统一通过 `error.userMessage` 展示：

| 错误 | 展示文案 / 行为 |
| --- | --- |
| `server(statusCode, message)` | 优先展示服务端 `message`；为空时展示 `服务暂时不可用（statusCode）` |
| `invalidResponse` | `服务器响应无效`（HTTP 2xx 解码失败或缺少 data） |
| `transport(.notConnectedToInternet / .dataNotAllowed)` | `网络连接已断开，请检查网络设置` |
| `transport(.timedOut)` | `请求超时，请稍后重试` |
| `transport(.cannotFindHost / .cannotConnectToHost / .dnsLookupFailed)` | `无法连接服务器，请稍后重试` |
| `transport(.networkConnectionLost)` | `网络连接中断，请重试` |
| `CancellationError` | ViewModel 静默忽略，不展示错误 |

常见 HTTP 状态码：`400` 参数/业务校验、`401` 登录失效、`403` 账号禁用或无权限、`404` 资源不存在、`409` 冲突（邮箱已注册等）、`413` 上传文件过大、`429` 限流/登录锁定、`503` 邮件服务不可用。

---

## 8. 变更记录

- **2026-12-20**：统一客户端接口契约文档；对齐 `/chat/*` 的 `NetworkResponse` / `PageData<MsgResponse>` 结构；邮箱验证码登录改为「令牌 + `/user/info/person`」两步；已读接口改为提交消息 ID；`UserResponse` 增加 `email`、`avatarColor`；退出登录调用 `/user/info/logoff`；新增 `friend.request.changed` 事件处理；环境地址外置到 `Config/Info-*.plist`，Release 移除 ATS 放宽。
