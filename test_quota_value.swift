import Foundation

@main enum QuotaValueTests {
    static func main() {
        let now = 1_800_000_000.0
        let fresh = Quota(remaining: 72, reset: now + 3000, at: now - 60, source: "Claude CLI")
        assert(fresh.displayValue(now: now) == "72%")
        let cached = Quota(remaining: 72, reset: now + 3000, at: now - 600, source: "Claude CLI")
        assert(cached.displayValue(now: now) == "72%")
        assert(cached.receivedDescription(now: now)!.contains("10 min ago"))
        assert(cached.displayValue(now: now + 3001) == "—")
        assert(Quota(remaining: 50, at: now - 66).displayValue(now: now) == "—")
        assert(Quota(remaining: 50, at: now - 30).displayValue(now: now) == "50%")
        assert(Quota(remaining: 50, reset: now + 3600, at: now + 100, source: "Claude CLI").displayValue(now: now) == "—")
        let antigravity = Quota(remaining: 88, reset: now + 3000, at: now - 600, source: "Antigravity", expires: now + 3000)
        assert(antigravity.displayValue(now: now) == "88%")
        assert(antigravity.receivedDescription(now: now)! == "Antigravity snapshot · 10 min ago · cached")
        assert(antigravity.displayValue(now: now + 3001) == "—")
        let desktop = Quota(remaining: 55, at: now - 600, source: "Claude Desktop", expires: now + 3600)
        assert(desktop.displayValue(now: now) == "55%")
        assert(desktop.receivedDescription(now: now)! == "Desktop snapshot · 10 min ago · cached")
        assert(desktop.displayValue(now: now + 3601) == "—")
        assert(Quota(remaining: 55, at: now - 60, source: "Claude Desktop").displayValue(now: now) == "—")
        assert(Quota(remaining: 55, reset: now + 100, at: now - 60, source: "Claude Desktop", expires: now + 100).displayValue(now: now) == "55%")
        let code = Quota(remaining: 64, reset: now + 3000, at: now - 30, source: "Claude Code", expires: now + 3000)
        assert(code.displayValue(now: now) == "64%")
        assert(code.receivedDescription(now: now)! == "Claude Code response · just now")
        let week = 604800.0
        let saving = QuotaPace.make(remaining: 27, reset: now + 90000, window: week, now: now)!
        assert(abs(saving.used - 0.73) < 0.001 && abs(saving.elapsed - (1 - 90000 / week)) < 0.001 && saving.level == .saving)
        assert(QuotaPace.make(remaining: 50, reset: now + week / 2, window: week, now: now)!.level == .even)
        assert(QuotaPace.make(remaining: 30, reset: now + week / 2, window: week, now: now)!.level == .fast)
        assert(QuotaPace.make(remaining: 8, reset: now + 600, window: 18000, now: now)!.level == .danger)
        assert(QuotaPace.make(remaining: 70, reset: now + 18000 * 0.9, window: 18000, now: now)!.level == .fast)
        assert(QuotaPace.make(remaining: 60, reset: now + 18000 * 0.9, window: 18000, now: now)!.level == .danger)
        let clamped = QuotaPace.make(remaining: 100, reset: now + week * 2, window: week, now: now)!
        assert(clamped.used == 0 && clamped.elapsed == 0)
        assert(QuotaPace.make(remaining: 50, reset: nil, window: week, now: now) == nil)
        let accounts: [MenuBarAccount] = [
            MenuBarAccount(id: "codex", mark: "CX", five: Quota(remaining: 95, at: now - 10), week: Quota(remaining: 84, at: now - 10)),
            MenuBarAccount(id: "claude:CC", mark: "CC", five: cached, week: Quota(remaining: 25, reset: now + 90000, at: now - 600, source: "Claude Code")),
            MenuBarAccount(id: "agy:default", mark: "A1", five: Quota(remaining: 92, reset: now + 3000, at: now - 30, source: "Antigravity"), week: Quota(remaining: 50, reset: now + 90000, at: now - 30, source: "Antigravity")),
            MenuBarAccount(id: "agy:account-2", mark: "A2", five: Quota(error: "Sign in required"), week: Quota(error: "Sign in required")),
        ]
        assert(MenuBarTitle.format(accounts: accounts, disabled: [], now: now) == "CX 95%/84%  CC 72%/25%  A1 92%/50%  A2 —/—")
        assert(MenuBarTitle.format(accounts: accounts, disabled: ["codex", "agy:account-2"], now: now) == "CC 72%/25%  A1 92%/50%")
        assert(MenuBarTitle.format(accounts: accounts, disabled: Set(accounts.map(\.id)), now: now) == "No accounts")
        let encoded = try! JSONEncoder().encode(ProbeConfig(disabledAccounts: ["codex", "agy:account-2"]))
        let decoded = try! JSONDecoder().decode(ProbeConfig.self, from: encoded)
        assert(decoded.disabledAccounts == ["codex", "agy:account-2"])
        print("Quota freshness, menu bar format and probe config checks passed")
    }
}
