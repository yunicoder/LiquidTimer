import SwiftUI
import AppKit

/// 全体の大きさ倍率（比率を保ったまま拡大縮小できる単一ノブ）
let pebbleScale: CGFloat = 0.82

// MARK: - Color helper
extension Color {
    /// 0xRRGGBB 形式から生成（任意でアルファ指定）
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue:  Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Design Tokens（Liquid Pebble）
enum Tok {
    static let gradStart = Color(hex: 0xFFB273)
    static let gradMid   = Color(hex: 0xFF7EA0)
    static let gradEnd   = Color(hex: 0xFF5D8F)

    static let iconPrimary = Color(hex: 0xC94A72)
    static let presetText   = Color(hex: 0x7A3A4A)
    static let inputText    = Color(hex: 0xD6336C)   // 編集時の入力文字（濃いピンク）

    /// 135° グラデ（数字・主ボタン・選択中プリセット）
    static var grad: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: gradStart, location: 0.0),
                .init(color: gradMid,   location: 0.55),
                .init(color: gradEnd,   location: 1.0),
            ],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    /// ペブル表面の縦グラデ（背景がよく透けるようさらに薄め）
    static var surface: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(hex: 0xFFF6F0, alpha: 0.12), location: 0.0),
                .init(color: Color(hex: 0xFFC3B6, alpha: 0.07), location: 0.5),
                .init(color: Color(hex: 0xFF94AB, alpha: 0.06), location: 1.0),
            ],
            startPoint: .top, endPoint: .bottom
        )
    }
}

// MARK: - NSVisualEffectView ラッパー（背景ブラー）
struct VisualEffectBlur: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .hudWindow
    var blendingMode: NSVisualEffectView.BlendingMode = .behindWindow
    /// 小さいほどブラーが弱まり、背景がそのまま透けて見える
    var opacity: CGFloat = 1

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        view.isEmphasized = true
        view.alphaValue = opacity
        return view
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.alphaValue = opacity
    }
}

// MARK: - 押下スケール用ジェスチャ
extension View {
    func pressScale(_ pressed: Binding<Bool>) -> some View {
        self.simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.linear(duration: 0.12)) { pressed.wrappedValue = true } }
                .onEnded   { _ in withAnimation(.linear(duration: 0.12)) { pressed.wrappedValue = false } }
        )
    }
}

// MARK: - ペブル背景（表面グラデ + ブラー + インセット影 + スペキュラ）
struct LiquidPebbleBackground: View {
    var cornerRadius: CGFloat = 48 * pebbleScale

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            VisualEffectBlur(opacity: 0.30)
            shape.fill(Tok.surface)
            shape.fill(
                RadialGradient(
                    colors: [Color(hex: 0xFF8C78, alpha: 0.12), .clear],
                    center: .bottom, startRadius: 0, endRadius: 260 * pebbleScale
                )
            )
            GeometryReader { g in
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [.white.opacity(0.9), .clear],
                            center: .center, startRadius: 0, endRadius: max(g.size.width, 1) * 0.16
                        )
                    )
                    .frame(width: g.size.width * 0.7, height: 18 * pebbleScale)
                    .position(x: g.size.width / 2, y: 15 * pebbleScale)
            }
        }
        .clipShape(shape)
        .overlay(
            shape.strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: .white.opacity(0.95), location: 0.0),
                        .init(color: .white.opacity(0.0),  location: 0.14),
                        .init(color: Color(hex: 0xFF7896, alpha: 0.0),  location: 0.82),
                        .init(color: Color(hex: 0xFF7896, alpha: 0.27), location: 1.0),
                    ],
                    startPoint: .top, endPoint: .bottom
                ),
                lineWidth: 1.3 * pebbleScale
            )
        )
    }
}

// MARK: - アイコン（仕様書の SVG パスを再現）

struct PlayIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let s = rect.width / 24
        var p = Path()
        p.move(to: CGPoint(x: 7.5 * s, y: 5.2 * s))
        p.addLine(to: CGPoint(x: 18.5 * s, y: 12 * s))
        p.addLine(to: CGPoint(x: 7.5 * s, y: 18.8 * s))
        p.closeSubpath()
        return p
    }
}

struct PauseIcon: View {
    var size: CGFloat = 26
    var color: Color = .white
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24
            ctx.fill(Path(roundedRect: CGRect(x: 7 * s, y: 5 * s, width: 3.5 * s, height: 14 * s),
                          cornerRadius: 1.4 * s), with: .color(color))
            ctx.fill(Path(roundedRect: CGRect(x: 13.5 * s, y: 5 * s, width: 3.5 * s, height: 14 * s),
                          cornerRadius: 1.4 * s), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

struct RewindIcon: View {
    var size: CGFloat = 20
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24
            let style = StrokeStyle(lineWidth: 1.8 * s, lineCap: .round, lineJoin: .round)
            var arc = Path()
            arc.addArc(center: CGPoint(x: 12 * s, y: 12 * s), radius: 8 * s,
                       startAngle: .degrees(210), endAngle: .degrees(140), clockwise: false)
            ctx.stroke(arc, with: .color(color), style: style)
            var head = Path()
            head.move(to: CGPoint(x: 3.5 * s, y: 4 * s))
            head.addLine(to: CGPoint(x: 3.5 * s, y: 8.5 * s))
            head.addLine(to: CGPoint(x: 8 * s, y: 8.5 * s))
            ctx.stroke(head, with: .color(color), style: style)
        }
        .frame(width: size, height: size)
    }
}

struct SettingsIcon: View {
    var size: CGFloat = 20
    var color: Color
    var body: some View {
        Canvas { ctx, sz in
            let s = sz.width / 24
            let style = StrokeStyle(lineWidth: 1.8 * s, lineCap: .round)
            var l1 = Path(); l1.move(to: CGPoint(x: 4 * s, y: 7 * s)); l1.addLine(to: CGPoint(x: 20 * s, y: 7 * s))
            var l2 = Path(); l2.move(to: CGPoint(x: 4 * s, y: 17 * s)); l2.addLine(to: CGPoint(x: 20 * s, y: 17 * s))
            ctx.stroke(l1, with: .color(color), style: style)
            ctx.stroke(l2, with: .color(color), style: style)
            ctx.fill(Path(ellipseIn: CGRect(x: (9 - 2.4) * s, y: (7 - 2.4) * s, width: 4.8 * s, height: 4.8 * s)), with: .color(color))
            ctx.fill(Path(ellipseIn: CGRect(x: (15 - 2.4) * s, y: (17 - 2.4) * s, width: 4.8 * s, height: 4.8 * s)), with: .color(color))
        }
        .frame(width: size, height: size)
    }
}

// MARK: - 副ボタン（リセット / 設定）
struct SideButton<Icon: View>: View {
    let action: () -> Void
    let icon: Icon
    @State private var pressed = false

    init(action: @escaping () -> Void, @ViewBuilder icon: () -> Icon) {
        self.action = action
        self.icon = icon()
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(
                    LinearGradient(
                        colors: [.white.opacity(0.59), Color(hex: 0xFFC9C9, alpha: 0.29)],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                Circle().strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(1.0), location: 0.0),
                            .init(color: .white.opacity(0.0), location: 0.22),
                            .init(color: Color(hex: 0xFF8CA0, alpha: 0.0), location: 0.7),
                            .init(color: Color(hex: 0xFF8CA0, alpha: 0.3), location: 1.0),
                        ],
                        startPoint: .top, endPoint: .bottom
                    ),
                    lineWidth: 1.3 * pebbleScale
                )
                icon
            }
            .frame(width: 48 * pebbleScale, height: 48 * pebbleScale)
            .scaleEffect(pressed ? 0.95 : 1)
            .shadow(color: Color(hex: 0xFF788C, alpha: 0.4), radius: 6 * pebbleScale, y: 4 * pebbleScale)
            .shadow(color: .black.opacity(0.15), radius: 12 * pebbleScale, y: 10 * pebbleScale)
        }
        .buttonStyle(.plain)
        .pressScale($pressed)
    }
}

// MARK: - 主ボタン（再生 / 一時停止）
struct PlayButton: View {
    let running: Bool
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle().fill(Tok.grad)
                Circle().strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.6), location: 0.0),
                            .init(color: .white.opacity(0.0), location: 0.28),
                        ],
                        startPoint: .top, endPoint: .bottom
                    ),
                    lineWidth: 1.5 * pebbleScale
                )
                if running {
                    PauseIcon(size: 26 * pebbleScale)
                } else {
                    PlayIcon().fill(Color.white).frame(width: 26 * pebbleScale, height: 26 * pebbleScale)
                }
            }
            .frame(width: 64 * pebbleScale, height: 64 * pebbleScale)
            .scaleEffect(pressed ? 0.95 : 1)
            // 控えめなピンクの影だけ（眩しいグローは除去）
            .shadow(color: Color(hex: 0xFF5A82, alpha: 0.30),
                    radius: (running ? 6 : 8) * pebbleScale, y: (running ? 4 : 6) * pebbleScale)
            .animation(.easeInOut(duration: 0.2), value: running)
        }
        .buttonStyle(.plain)
        .pressScale($pressed)
    }
}

// MARK: - 編集モード用パーツ（その場でSet Time）

struct NumberField: View {
    @Binding var value: String
    let label: String

    var body: some View {
        VStack(spacing: 5 * pebbleScale) {
            TextField("", text: $value)
                .textFieldStyle(.plain)
                .font(.system(size: 34 * pebbleScale, weight: .medium, design: .rounded))
                .monospacedDigit()
                .multilineTextAlignment(.center)
                .foregroundStyle(Tok.inputText)
                .frame(width: 92 * pebbleScale, height: 54 * pebbleScale)
                .background(
                    RoundedRectangle(cornerRadius: 16 * pebbleScale, style: .continuous)
                        .fill(.white.opacity(0.4))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16 * pebbleScale, style: .continuous)
                                .strokeBorder(.white.opacity(0.8), lineWidth: 1)
                        )
                )

            Text(label)
                .font(.system(size: 10 * pebbleScale, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(Tok.presetText.opacity(0.75))
        }
    }
}

struct PebbleTextButton: ButtonStyle {
    let prominent: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14 * pebbleScale, weight: .semibold))
            .foregroundStyle(prominent ? AnyShapeStyle(.white) : AnyShapeStyle(Tok.presetText))
            .padding(.horizontal, 20 * pebbleScale)
            .padding(.vertical, 9 * pebbleScale)
            .background(
                Group {
                    if prominent {
                        Capsule().fill(Tok.grad)
                    } else {
                        Capsule().fill(.white.opacity(0.55))
                    }
                }
            )
            .overlay(Capsule().strokeBorder(.white.opacity(prominent ? 0.4 : 0.8), lineWidth: 0.8))
            .shadow(color: prominent ? Color(hex: 0xFF5A82, alpha: 0.4) : .clear, radius: 7 * pebbleScale, y: 4 * pebbleScale)
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
