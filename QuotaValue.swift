import Foundation

struct Quota: Codable {
    var remaining: Double?
    var reset: Double?
    var resetText: String?
    var at: Double?
    var error: String?
    var source: String?
    var expires: Double?

    // Claude and Antigravity readings are kept between reads; they stay valid until their window ends.
    var isLocalRecord: Bool { ["Claude Code", "Claude CLI", "Claude Desktop", "Antigravity"].contains(source ?? "") }

    func isValid(now: Double) -> Bool {
        guard let remaining, remaining.isFinite, (0...100).contains(remaining),
              let at, at.isFinite, now - at >= -5, error == nil else { return false }
        if isLocalRecord {
            return (expires ?? reset).map { $0.isFinite && $0 > now } ?? false
        }
        return now - at < 65
    }
    func displayValue(now: Double) -> String {
        guard isValid(now: now), let remaining else { return "—" }
        return String(format: "%.0f%%", remaining)
    }
    func receivedDescription(now: Double) -> String? {
        guard isLocalRecord, let at else { return nil }
        let minutes = max(0, Int((now - at) / 60))
        let age = minutes < 1 ? "just now" : (minutes < 60 ? "\(minutes) min ago" : "\(minutes / 60) hr \(minutes % 60) min ago")
        let label: String
        switch source {
        case "Claude Desktop": label = "Desktop snapshot"
        case "Claude CLI": label = "CLI response"
        case "Antigravity": label = "Antigravity snapshot"
        default: label = "Claude Code response"
        }
        return "\(label) · \(age)" + (minutes >= 5 ? " · cached" : "")
    }
    var valid: Bool { isValid(now: Date().timeIntervalSince1970) }
    var value: String { displayValue(now: Date().timeIntervalSince1970) }
}

/// Usage pace inside one quota window: how much is used vs. how much of the window has passed.
struct QuotaPace: Equatable {
    enum Level: Equatable { case saving, even, fast, danger }
    var used: Double      // 0...1 of the quota already spent
    var elapsed: Double   // 0...1 of the window already passed
    var level: Level

    /// `window` is the full window length in seconds (5 h = 18000, week = 604800).
    static func make(remaining: Double, reset: Double?, window: Double, now: Double) -> QuotaPace? {
        guard remaining.isFinite, let reset, reset.isFinite, window > 0 else { return nil }
        let used = min(max(1 - remaining / 100, 0), 1)
        let elapsed = min(max(1 - (reset - now) / window, 0), 1)
        let gap = used - elapsed
        let level: Level = remaining <= 10 || gap > 0.25 ? .danger : (gap > 0.10 ? .fast : (gap < -0.10 ? .saving : .even))
        return QuotaPace(used: used, elapsed: elapsed, level: level)
    }

    var label: String {
        switch level {
        case .saving: return "Below pace"
        case .even: return "On pace"
        case .fast: return "Above pace"
        case .danger: return "At risk"
        }
    }
}

struct MenuBarAccount: Codable {
    var id: String
    var mark: String
    var five: Quota?
    var week: Quota?
}

enum MenuBarTitle {
    /// Unified compact format: `<mark> <5h>/<week>` for every enabled account.
    static func format(accounts: [MenuBarAccount], disabled: Set<String>, now: Double) -> String {
        let parts = accounts.compactMap { acc -> String? in
            guard !disabled.contains(acc.id) else { return nil }
            let five = acc.five?.displayValue(now: now) ?? "—"
            let week = acc.week?.displayValue(now: now) ?? "—"
            return "\(acc.mark) \(five)/\(week)"
        }
        return parts.isEmpty ? "No accounts" : parts.joined(separator: "  ")
    }
}

struct ProbeConfig: Codable, Equatable {
    var disabledAccounts: [String] = []
}
