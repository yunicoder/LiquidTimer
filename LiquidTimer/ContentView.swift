import SwiftUI
import AppKit

struct ContentView: View {
    @StateObject private var engine = TimerEngine()
    @State private var editMinutes: String = "5"
    @State private var editSeconds: String = "0"
    @State private var isHovering = false

    private let presets: [(label: String, seconds: Int)] = [
        ("10s", 10), ("5m", 300), ("10m", 600), ("25m", 1500), ("30m", 1800)
    ]

    var body: some View {
        pebble
            .padding(80 * pebbleScale)       // 影が切れないよう周囲に余白
            .fixedSize()
    }

    // MARK: - ペブル本体
    private var pebble: some View {
        ZStack {
            LiquidPebbleBackground(cornerRadius: 48 * pebbleScale)

            if engine.isEditing {
                editView
            } else {
                timerView
            }
        }
        .frame(width: 420 * pebbleScale)
        // 右上：ホバー時だけ出る終了ボタン
        .overlay(alignment: .topTrailing) {
            if isHovering {
                Button { NSApp.terminate(nil) } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9 * pebbleScale, weight: .bold))
                        .foregroundStyle(.white.opacity(0.95))
                        .frame(width: 20 * pebbleScale, height: 20 * pebbleScale)
                        .background(Circle().fill(Tok.iconPrimary.opacity(0.9)))
                }
                .buttonStyle(.plain)
                .transition(.opacity.combined(with: .scale))
                .padding(.top, 16 * pebbleScale)
                .padding(.trailing, 32 * pebbleScale)
            }
        }
        .onHover { h in
            withAnimation(.easeOut(duration: 0.18)) { isHovering = h }
        }
        // 外側のドロップシャドウ（ピンク基調のみ。黒影は白背景で汚れて見えるため不使用）
        .shadow(color: .white.opacity(0.6), radius: 0.5 * pebbleScale, y: 2 * pebbleScale)
        .shadow(color: Color(hex: 0xFF6482, alpha: 0.45), radius: 22 * pebbleScale, y: 20 * pebbleScale)
        .shadow(color: Color(hex: 0xFF5A82, alpha: 0.18), radius: 40 * pebbleScale, y: 30 * pebbleScale)
    }

    // MARK: - タイマー表示
    private var timerView: some View {
        VStack(spacing: 0) {
            Text(engine.displayString)
                .font(.system(size: 84 * pebbleScale, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .tracking(-3.4 * pebbleScale)
                .foregroundStyle(Tok.grad)
                .padding(.top, 10 * pebbleScale)
                .padding(.bottom, 18 * pebbleScale)
                .onTapGesture(count: 2) { beginEditing() }

            HStack(spacing: 18 * pebbleScale) {
                SideButton(action: { engine.reset() }) {
                    RewindIcon(size: 20 * pebbleScale, color: Tok.iconPrimary)
                }
                PlayButton(running: engine.isRunning) {
                    engine.toggle()
                }
                SideButton(action: { beginEditing() }) {
                    SettingsIcon(size: 20 * pebbleScale, color: Tok.iconPrimary)
                }
            }
        }
        .padding(EdgeInsets(top: 26 * pebbleScale, leading: 30 * pebbleScale,
                            bottom: 28 * pebbleScale, trailing: 30 * pebbleScale))
    }

    // MARK: - 編集（Set Time）
    private var editView: some View {
        VStack(spacing: 14 * pebbleScale) {
            Text("SET TIME")
                .font(.system(size: 11 * pebbleScale, weight: .semibold))
                .tracking(2)
                .foregroundStyle(Tok.presetText.opacity(0.7))

            HStack(spacing: 10 * pebbleScale) {
                NumberField(value: $editMinutes, label: "MIN")
                Text(":")
                    .font(.system(size: 40 * pebbleScale, weight: .medium, design: .rounded))
                    .foregroundStyle(Tok.inputText.opacity(0.85))
                NumberField(value: $editSeconds, label: "SEC")
            }

            HStack(spacing: 8 * pebbleScale) {
                ForEach(presets, id: \.label) { preset in
                    presetPill(preset)
                }
            }

            HStack(spacing: 12 * pebbleScale) {
                Button("Cancel") {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        engine.isEditing = false
                    }
                }
                .buttonStyle(PebbleTextButton(prominent: false))

                Button("Set") {
                    let m = Int(editMinutes) ?? 0
                    let s = Int(editSeconds) ?? 0
                    let total = TimeInterval(m * 60 + s)
                    if total > 0 {
                        engine.pause()
                        engine.setDuration(total)
                    }
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        engine.isEditing = false
                    }
                }
                .buttonStyle(PebbleTextButton(prominent: true))
            }
        }
        .padding(EdgeInsets(top: 22 * pebbleScale, leading: 26 * pebbleScale,
                            bottom: 24 * pebbleScale, trailing: 26 * pebbleScale))
    }

    private func presetPill(_ preset: (label: String, seconds: Int)) -> some View {
        let current = (Int(editMinutes) ?? 0) * 60 + (Int(editSeconds) ?? 0)
        let active = current == preset.seconds
        return Button {
            editMinutes = "\(preset.seconds / 60)"
            editSeconds = "\(preset.seconds % 60)"
        } label: {
            Text(preset.label)
                .font(.system(size: 13 * pebbleScale, weight: .semibold))
                .foregroundStyle(active ? .white : Tok.presetText)
                .frame(maxWidth: .infinity)
                .frame(height: 34 * pebbleScale)
                .background(
                    Group {
                        if active {
                            RoundedRectangle(cornerRadius: 12 * pebbleScale, style: .continuous).fill(Tok.grad)
                        } else {
                            RoundedRectangle(cornerRadius: 12 * pebbleScale, style: .continuous).fill(.white.opacity(0.55))
                        }
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12 * pebbleScale, style: .continuous)
                        .strokeBorder(.white.opacity(active ? 0.5 : 0.85), lineWidth: 0.8)
                )
                .shadow(color: active ? Color(hex: 0xFF5A82, alpha: 0.5) : .clear, radius: 7 * pebbleScale, y: 5 * pebbleScale)
        }
        .buttonStyle(.plain)
    }

    private func beginEditing() {
        guard !engine.isRunning else { return }
        let total = Int(engine.totalDuration)
        editMinutes = "\(total / 60)"
        editSeconds = "\(total % 60)"
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            engine.isEditing = true
        }
    }
}
