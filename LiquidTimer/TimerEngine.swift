import Foundation
import SwiftUI
import AppKit

@MainActor
final class TimerEngine: ObservableObject {
    @Published var remaining: TimeInterval = 5 * 60   // デフォルト5分
    @Published var totalDuration: TimeInterval = 5 * 60
    @Published var isRunning: Bool = false
    @Published var isEditing: Bool = false

    private var timer: Timer?
    private var endDate: Date?

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return max(0, min(1, 1 - remaining / totalDuration))
    }

    var displayString: String {
        let total = Int(ceil(remaining))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        } else {
            return String(format: "%02d:%02d", m, s)
        }
    }

    func toggle() {
        isRunning ? pause() : start()
    }

    func start() {
        guard remaining > 0 else { return }
        isRunning = true
        endDate = Date().addingTimeInterval(remaining)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
        endDate = nil
    }

    func reset() {
        pause()
        remaining = totalDuration
    }

    func setDuration(_ seconds: TimeInterval) {
        let clamped = max(1, seconds)
        totalDuration = clamped
        remaining = clamped
    }

    private func tick() {
        guard let endDate else { return }
        let newRemaining = endDate.timeIntervalSinceNow
        if newRemaining <= 0 {
            remaining = 0
            pause()
            fireCompletion()
        } else {
            remaining = newRemaining
        }
    }

    private func fireCompletion() {
        // システム音を鳴らす
        NSSound(named: NSSound.Name("Glass"))?.play()
        // Dockアイコンを跳ねさせる
        NSApp.requestUserAttention(.criticalRequest)
    }
}
