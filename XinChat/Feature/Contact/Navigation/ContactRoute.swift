//
//  ContactRoute.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/24.
//

enum ContactRoute: Hashable {
    case addFriend
    case friendRequest
    case chatDetail(Conversation)
}
