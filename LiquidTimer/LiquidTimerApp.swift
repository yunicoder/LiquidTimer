import SwiftUI
import AppKit

@main
struct LiquidTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // ウィンドウは AppDelegate 側でボーダーレス生成するため、ここは空シーン
        Settings { EmptyView() }
    }
}

/// ボーダーレスでもキーウィンドウになれる（テキスト入力可）ウィンドウ
final class FloatingPebbleWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)

        // SwiftUI の中身をホスト（コンテンツに合わせて自動リサイズ）
        let host = NSHostingController(rootView: ContentView())

        let w = FloatingPebbleWindow(contentViewController: host)
        w.styleMask = [.borderless]      // タイトルバー・枠を一切持たない＝外側の四角が消える
        w.isOpaque = false
        w.backgroundColor = .clear
        w.hasShadow = false              // 影は SwiftUI 側でピンク基調を自前描画
        w.level = .floating              // 常に最前面
        w.collectionBehavior = [.canJoinAllSpaces, .stationary]
        w.isMovableByWindowBackground = true   // 背景ドラッグで移動
        w.isReleasedWhenClosed = false
        w.center()
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        self.window = w
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
