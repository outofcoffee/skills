import CoreGraphics
import Foundation

// Usage: swift window-list.swift [--all] [owner-or-window-name-filter]
// By default, print menu-layer candidates and their on-screen status. These are
// candidates, not proof that a menu is open; confirm the menu in a fresh capture.

let arguments = CommandLine.arguments.dropFirst()
let showAll = arguments.contains("--all")
let filter = arguments.first { $0 != "--all" }

guard let windows = CGWindowListCopyWindowInfo(.optionAll, kCGNullWindowID) as? [[String: Any]] else {
    fputs("Unable to read the macOS window list\n", stderr)
    exit(1)
}

for window in windows {
    let owner = window[kCGWindowOwnerName as String] as? String ?? ""
    let name = window[kCGWindowName as String] as? String ?? ""
    if let filter, !owner.localizedCaseInsensitiveContains(filter), !name.localizedCaseInsensitiveContains(filter) {
        continue
    }

    let number = window[kCGWindowNumber as String] as? Int ?? 0
    let layer = window[kCGWindowLayer as String] as? Int ?? 0
    let isOnscreen = window[kCGWindowIsOnscreen as String] as? Bool ?? false
    let menuCandidate = layer >= 100 && layer < 200
    if !showAll && !menuCandidate {
        continue
    }

    let bounds = window[kCGWindowBounds as String] as? [String: Any] ?? [:]
    print("number=\(number) layer=\(layer) onscreen=\(isOnscreen) menuCandidate=\(menuCandidate) owner=\(owner) name=\(name) bounds=\(bounds)")
}
