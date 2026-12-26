import AppKit

@main @MainActor
final class QuotaBar: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    var timer: Timer?

    static func main() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        let delegate = QuotaBar()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        refresh()
        timer = Timer.scheduledTimer(timeInterval: 15, target: self,
                                    selector: #selector(refresh), userInfo: nil, repeats: true)
    }

    @objc func refresh() {
        let menu = NSMenu()
        let now = Date().timeIntervalSince1970
        let path = CommandLine.arguments.dropFirst().first ?? "quota.json"
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            let accounts = try JSONDecoder().decode([MenuBarAccount].self, from: data)
            item.button?.title = MenuBarTitle.format(accounts: accounts, disabled: [], now: now)
            for account in accounts {
                menu.addItem(withTitle: account.mark, action: nil, keyEquivalent: "")
                for (label, reading, window) in [("5 hours", account.five, 18000.0),
                                                  ("7 days", account.week, 604800.0)] {
                    var text = reading?.displayValue(now: now) ?? "—"
                    if let reading, reading.isValid(now: now), let remaining = reading.remaining,
                       let pace = QuotaPace.make(remaining: remaining, reset: reading.reset,
                                                 window: window, now: now) {
                        text += " remaining · " + pace.label
                    }
                    menu.addItem(withTitle: "\(label)    \(text)", action: nil, keyEquivalent: "")
                }
                menu.addItem(.separator())
            }
        } catch {
            item.button?.title = "QuotaBar"
            menu.addItem(withTitle: "Check the snapshot file", action: nil, keyEquivalent: "")
        }
        let reload = menu.addItem(withTitle: "Refresh", action: #selector(refresh), keyEquivalent: "r")
        reload.target = self
        menu.addItem(withTitle: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        item.menu = menu
    }
}
