import AppKit
import SwiftUI

@MainActor
enum ToolbarVerification {
    static func renderHUD(to path: String) -> Bool {
        _ = NSApplication.shared
        let model = AppModel()
        model.phase = .paused; model.startedAt = Date(); model.status = "已暂停 · 可继续或结束保存"
        return renderVariants(CaptureHUD(model: model), to: path, size: NSSize(width: 382, height: 78))
    }
    static func render(to path: String) -> Bool {
        _ = NSApplication.shared
        let document = EditorDocument(image: EditorVerification.fixture())
        return renderVariants(FloatingEditorToolbar(document: document, canSwitch: true,
            save: {}, copy: {}, switchMode: { _ in }, close: {}), to: path, size: FloatingEditorToolbar.size)
    }
    private static func renderVariants<V: View>(_ root: V, to path: String, size: NSSize) -> Bool {
        WorkspaceTheme.shared.apply()
        let url = URL(fileURLWithPath: path)
        let current: ColorScheme = NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .dark : .light
        for (suffix, scheme) in [("", current), ("-light", ColorScheme.light), ("-dark", ColorScheme.dark)] {
            let output = suffix.isEmpty ? url : URL(fileURLWithPath: url.deletingPathExtension().path + suffix + ".png")
            guard renderView(root, to: output, size: size, scheme: scheme) else { return false }
        }
        return true
    }
    private static func renderView<V: View>(_ root: V, to url: URL, size: NSSize, scheme: ColorScheme) -> Bool {
        let view = NSHostingView(rootView: root.environment(\.colorScheme, scheme))
        let window = NSWindow(contentRect: NSRect(origin: NSPoint(x: -10000, y: -10000), size: size), styleMask: .borderless, backing: .buffered, defer: false)
        window.isOpaque = false; window.backgroundColor = .clear
        window.appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        window.contentView = view
        view.frame = NSRect(origin: .zero, size: size)
        view.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.15))
        guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return false }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        guard let data = bitmap.representation(using: .png, properties: [:]) else { return false }
        do { try data.write(to: url); print("Rendered: \(url.lastPathComponent)"); return true }
        catch { print(error); return false }
    }
}
