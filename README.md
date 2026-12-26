# QuotaBar

See remaining five-hour and weekly quotas in the macOS menu bar. Open the menu to compare usage with elapsed time. For example, using 70% halfway through the week puts you above pace.

## Run on macOS

With Swift and Python 3 installed, run these commands from the project directory.

    mkdir -p .build
    swiftc QuotaValue.swift QuotaBar.swift -o .build/QuotaBar
    python3 demo.py > quota.json
    .build/QuotaBar quota.json

The example displays **Demo 64%/30%**. Readings older than 65 seconds turn into dashes. Run the demo again to refresh them. The app rereads the file every 15 seconds.

## Feed your own readings

Use the JSON array printed by the demo as a template. The fields *at* and *reset* are Unix timestamps in seconds. Write snapshots atomically. The optional source labels Claude Code, Claude CLI, Claude Desktop and Antigravity enable cached readings until their explicit expiry or reset.

This public build accepts local snapshots only. No account login, background agent or network access is required.

## Test

    mkdir -p .build
    swiftc QuotaValue.swift test_quota_value.swift -o .build/check
    .build/check
