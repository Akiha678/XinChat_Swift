import Foundation

/// 用户协议与隐私政策类型及内容，作为设计系统共享展示模型供认证模块与 PolicyView 复用。
nonisolated enum PolicyType: String, Hashable, Sendable {
    case userAgreement
    case privacyPolicy

    var title: String {
        switch self {
        case .userAgreement:
            return "用户协议"
        case .privacyPolicy:
            return "隐私政策"
        }
    }

    /// 按空行拆分后的段落列表，供协议页面逐段排版。
    var paragraphs: [String] {
        content
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var content: String {
        switch self {
        case .userAgreement:
            """
            欢迎使用 XinChat 通讯服务！

            一、特别提示
            在使用 XinChat 服务之前，请您仔细阅读本《用户服务协议》（以下简称“本协议”）。若您使用 XinChat，即表示您已充分理解并同意接受本协议的全部条款。

            二、账号注册与使用
            1. 本应用支持邮箱快速登录，首次登录将自动为您完成账号创建。
            2. 您有义务妥善保管您的登录凭证与账户信息。
            3. 用户不得利用本服务制作、复制、发布、传播违法违规、骚扰、诽谤等不良信息。

            三、知识产权与服务终止
            XinChat 拥有产品全部知识产权。如发现恶意攻击、群发骚扰消息或盗用他人身份的行为，系统有权注销或封禁相关账号。

            四、协议修改
            我们可能会适时修改本协议，修订后的协议一经公布即生效。
            """
        case .privacyPolicy:
            """
            我们非常重视用户的隐私和个人信息保护。本指引旨在向您说明我们如何收集、使用和保护您的个人信息：

            一、信息收集与使用
            1. 账号信息：登录时我们收集您的邮箱地址，用于身份验证、接收安全验证码及账户安全保障。
            2. 个人资料：您可以选择设置昵称与头像，用于好友识别与通讯交流。
            3. 消息通讯：为了向您提供即时通讯服务，我们会传输您发送的文字与多媒体消息，具体加密方式以服务端部署配置为准。

            二、数据存储与安全
            1. 您的登录凭证通过 iOS Keychain 硬件级安全存储。
            2. 我们绝不会向任何未经授权的第三方出售或共享您的个人隐私数据。

            三、您的权利
            您可以随时在“我的”页面修改您的个人信息、更新密码或退出登录。
            """
        }
    }
}
