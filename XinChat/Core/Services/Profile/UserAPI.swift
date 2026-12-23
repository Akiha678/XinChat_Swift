/// 用户资料与登录态相关接口。
enum UserAPI {
    static let person = APIEndpoint(path: "/user/info/person")
    static let logoff = APIEndpoint(path: "/user/info/logoff", method: .post)
}
