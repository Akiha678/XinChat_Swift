import Foundation

/// 联系人列表行展示模型。
struct ContactItem: Identifiable, Equatable, Sendable {
    let id: Int
    let name: String
    let subtitle: String
    let colorSeed: Int

    init(contact: Contact) {
        self.id = contact.id
        self.name = contact.name
        self.subtitle = "@\(contact.username) · \(contact.email.lowercased())"
        self.colorSeed = contact.id
    }
}

/// 联系人页面状态，保证加载、内容与错误互斥。
enum ContactsListState: Equatable, Sendable {
    case idle
    case loading
    case loaded(contacts: [ContactItem], pendingRequestCount: Int)
    case failed(String)
}
