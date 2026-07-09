import SwiftUI

// MARK: - Washi paper craft theme

enum Washi {
    // Paper
    static let cream = Color(red: 0.965, green: 0.937, blue: 0.882)
    static let creamDeep = Color(red: 0.929, green: 0.890, blue: 0.816)
    static let card = Color(red: 0.984, green: 0.965, blue: 0.925)
    static let grain = Color(red: 0.78, green: 0.72, blue: 0.62)

    // Accents
    static let terracotta = Color(red: 0.753, green: 0.376, blue: 0.243)
    static let terracottaSoft = Color(red: 0.886, green: 0.706, blue: 0.612)
    static let indigo = Color(red: 0.216, green: 0.286, blue: 0.478)
    static let indigoSoft = Color(red: 0.62, green: 0.66, blue: 0.78)
    static let moss = Color(red: 0.478, green: 0.518, blue: 0.314)
    static let mossSoft = Color(red: 0.72, green: 0.74, blue: 0.58)

    // Ink
    static let ink = Color(red: 0.227, green: 0.192, blue: 0.157)
    static let inkFaint = Color(red: 0.42, green: 0.38, blue: 0.33)

    // Paper face fills for diagrams
    static func paperTone(_ shade: Double) -> Color {
        let s = min(max(shade, 0), 1)
        return Color(red: 0.98 - 0.30 * s, green: 0.95 - 0.32 * s, blue: 0.88 - 0.34 * s)
    }

    static func backTone(_ shade: Double) -> Color {
        let s = min(max(shade, 0), 1)
        return Color(red: 0.88 - 0.18 * s, green: 0.62 - 0.16 * s, blue: 0.48 - 0.14 * s)
    }

    static func tierColor(_ tier: FoldTier) -> Color {
        switch tier {
        case .beginner: return moss
        case .intermediate: return indigo
        case .advanced: return terracotta
        case .expert: return Color(red: 0.42, green: 0.25, blue: 0.42)
        }
    }
}

// MARK: - Georgia serif type helpers

extension Font {
    static func washiTitle(_ size: CGFloat) -> Font { .custom("Georgia-Bold", size: size) }
    static func washiSerif(_ size: CGFloat) -> Font { .custom("Georgia", size: size) }
    static func washiItalic(_ size: CGFloat) -> Font { .custom("Georgia-Italic", size: size) }
}

// MARK: - Paper-grain background

/// Warm cream background with layered soft shapes and deterministic paper flecks.
struct PaperBackground: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                Washi.cream
                // Large soft tone patches, like uneven washi pulp
                Ellipse()
                    .fill(Washi.creamDeep.opacity(0.55))
                    .frame(width: w * 1.1, height: h * 0.5)
                    .rotationEffect(.degrees(-14))
                    .position(x: w * 0.2, y: h * 0.12)
                Ellipse()
                    .fill(Color.white.opacity(0.35))
                    .frame(width: w * 0.9, height: h * 0.42)
                    .rotationEffect(.degrees(10))
                    .position(x: w * 0.85, y: h * 0.55)
                Ellipse()
                    .fill(Washi.creamDeep.opacity(0.4))
                    .frame(width: w * 1.2, height: h * 0.45)
                    .rotationEffect(.degrees(-7))
                    .position(x: w * 0.4, y: h * 0.95)
                // Deterministic flecks
                Canvas { ctx, _ in
                    var seed: UInt64 = 0x9E3779B97F4A7C15
                    func rnd() -> Double {
                        seed = seed &* 6364136223846793005 &+ 1442695040888963407
                        return Double((seed >> 33) & 0xFFFFFF) / Double(0xFFFFFF)
                    }
                    for _ in 0..<140 {
                        let x = rnd() * w
                        let y = rnd() * h
                        let r = 0.6 + rnd() * 1.3
                        let rect = CGRect(x: x, y: y, width: r, height: r * (0.6 + rnd() * 0.8))
                        ctx.fill(Path(ellipseIn: rect),
                                 with: .color(Washi.grain.opacity(0.10 + rnd() * 0.12)))
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Shared chrome

struct WashiCard<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Washi.card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Washi.grain.opacity(0.35), lineWidth: 1)
                    )
                    .shadow(color: Washi.ink.opacity(0.06), radius: 5, x: 0, y: 3)
            )
    }
}

struct SectionHeading: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Text(text)
                .font(.washiTitle(20))
                .foregroundColor(Washi.ink)
            Rectangle()
                .fill(Washi.grain.opacity(0.5))
                .frame(height: 1)
        }
    }
}

struct WashiPrimaryButtonStyle: ButtonStyle {
    var color: Color = Washi.terracotta

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.washiTitle(17))
            .foregroundColor(Washi.card)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(color.opacity(configuration.isPressed ? 0.75 : 1))
            )
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
