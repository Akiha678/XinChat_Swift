//
//  TimeParser.swift
//  XinChat
//
//  Created by SeanChen on 2026/12/3.
//
import Foundation

/// 服务端时间解析与展示格式化工具。
nonisolated enum TimeParser {
    private static let fractionalISO8601 = Date.ISO8601FormatStyle(includingFractionalSeconds: true)
    private static let standardISO8601 = Date.ISO8601FormatStyle(includingFractionalSeconds: false)

    /// 解析 ISO8601 时间字符串（兼容带毫秒与不带毫秒格式）。
    static func parseISO8601(_ raw: String?) -> Date? {
        guard let raw, !raw.isEmpty else { return nil }
        if let date = try? fractionalISO8601.parse(raw) {
            return date
        }
        return try? standardISO8601.parse(raw)
    }

    /// 将服务端时间格式化为列表/气泡友好的相对时间（今天时分、昨天、同年日期、跨年日期）。
    static func formattedTime(
        from raw: String?,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> String {
        guard let date = parseISO8601(raw) else { return "" }

        if calendar.isDate(date, inSameDayAs: now) {
            return date.formatted(date: .omitted, time: .shortened)
        }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) {
            return "昨天"
        }
        if calendar.component(.year, from: date) == calendar.component(.year, from: now) {
            return date.formatted(.dateTime.month(.defaultDigits).day(.defaultDigits))
        }
        return date.formatted(.dateTime.year(.defaultDigits).month(.defaultDigits).day(.defaultDigits))
    }
}
