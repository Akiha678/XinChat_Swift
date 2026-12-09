//
//  TimeParser.swift
//  XinChat
//
//  Created by SeanChen on 2026/12/3.
//
import Foundation

/// 服务端时间转换
nonisolated enum TimeParser {
    static func formattedTime(from raw: String?) -> String {
        guard let raw, !raw.isEmpty else { return "" }
        if let date = try? Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(raw) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        if let date = try? Date.ISO8601FormatStyle(includingFractionalSeconds: false).parse(raw) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        return ""
    }
}
