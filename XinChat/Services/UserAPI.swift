import Alamofire

/// 用户资料与登录态相关接口。
enum UserAPI: APIEndpoint {
    case person
    case logoff

    var path: String {
        switch self {
        case .person: "/user/info/person"
        case .logoff: "/user/info/logoff"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .person: .get
        case .logoff: .post
        }
    }

    var parameters: Parameters? { nil }
}
