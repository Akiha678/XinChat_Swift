import Foundation

enum ServerEnvironment: String, CaseIterable {
    case dev = "dev"
    case stag = "stag"
    case prod = "prod"

    var displayName: String {
        switch self {
        case .dev: return "开发环境"
        case .stag: return "测试环境"
        case .prod: return "生产环境"
        }
    }

    /// 各环境对应的基础服务器地址，统一从按构建配置区分的 Info.plist 读取。
    /// Debug 使用 Config/Info-Debug.plist（允许连接 HTTP 开发服务器，可在设置页切换环境）；
    /// Release 使用 Config/Info-Release.plist（无 ATS 放宽，并强制要求 HTTPS）。
    var baseURL: URL {
        #if DEBUG
        switch self {
        case .dev:
            return Self.configuredURL(for: "XinChatBaseURLDev")
        case .stag:
            return Self.configuredURL(for: "XinChatBaseURLStag")
        case .prod:
            return Self.configuredURL(for: "XinChatBaseURLProd")
        }
        #else
        return Self.configuredURL(for: "XinChatBaseURLProd")
        #endif
    }

    private static func configuredURL(for key: String) -> URL {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: key) as? String,
              let url = URL(string: raw),
              let scheme = url.scheme?.lowercased(),
              !scheme.isEmpty else {
            preconditionFailure("Info.plist 缺少有效的 \(key) 配置")
        }
        #if !DEBUG
        precondition(scheme == "https", "Release 构建的 \(key) 必须使用 HTTPS")
        #endif
        return url
    }
}

/// 应用环境集中管理（支持多环境切换与生产环境锁定）
enum AppEnvironment {
    private static let environmentKey = "kAppServerEnvironmentKey"

    #if DEBUG
    /// 当前选中的服务器环境
    static var current: ServerEnvironment {
        get {
            guard let saved = UserDefaults.standard.string(forKey: environmentKey),
                  let env = ServerEnvironment(rawValue: saved) else {
                return .dev
            }
            return env
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: environmentKey)
        }
    }

    /// 便捷切换环境
    static func switchTo(_ environment: ServerEnvironment) {
        current = environment
    }
    #else
    /// 生产发布包强制锁定线上环境，不可被篡改
    static let current: ServerEnvironment = .prod

    /// Release 构建禁止切换环境（保留方法以兼容跨配置共享的调用点）
    static func switchTo(_ environment: ServerEnvironment) {}
    #endif

    /// REST API 根地址
    static var apiBaseURL: URL {
        current.baseURL
    }

    /// WebSocket 实时通信地址
    static var chatWebSocketURL: URL {
        guard var components = URLComponents(url: current.baseURL, resolvingAgainstBaseURL: false) else {
            return current.baseURL.appending(path: "ws/chat")
        }
        components.scheme = components.scheme == "https" ? "wss" : "ws"
        components.path = "/ws/chat"
        return components.url ?? current.baseURL.appending(path: "ws/chat")
    }
}
