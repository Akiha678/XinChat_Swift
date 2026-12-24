//
//  ProfileRoute.swift
//  XinChat
//
//  Created by Mac074 on 2026/12/24.
//

enum ProfileRoute: Identifiable {
    case setting
    
    var id: String {
        switch self {
        case .setting: "setting"
        }
    }
}
