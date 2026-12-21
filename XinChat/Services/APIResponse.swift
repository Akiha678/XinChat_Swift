import Foundation

/// 服务端统一响应包装（NetworkResponse<T>）。
nonisolated struct APIResponseDTO<T: Decodable & Sendable>: Decodable, Sendable {
    let code: Int?
    let message: String?
    let data: T?
}

/// 分页响应数据（PageData<T>）。
nonisolated struct PageDataDTO<T: Decodable & Sendable>: Decodable, Sendable {
    let list: [T]
    let pagination: PageMetaDTO?
}

/// 分页元信息（PageMeta）。
nonisolated struct PageMetaDTO: Decodable, Sendable {
    let total: Int
    let size: Int
    let page: Int
}
