import SwiftUI

// MARK: - Custom Shape icons (no SF Symbols, no emoji)

/// Sheet of paper with a folded-down corner.
struct FoldedSheetShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let fold: CGFloat = 0.38
        p.move(to: CGPoint(x: r.minX + r.width * 0.08, y: r.minY))
        p.addLine(to: CGPoint(x: r.minX + r.width * (1 - fold), y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + r.height * fold))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.08, y: r.maxY))
        p.closeSubpath()
        // fold triangle
        p.move(to: CGPoint(x: r.minX + r.width * (1 - fold), y: r.minY))
        p.addLine(to: CGPoint(x: r.minX + r.width * (1 - fold), y: r.minY + r.height * fold))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + r.height * fold))
        return p
    }
}

/// Open book with a center spine.
struct CodexBookShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let midX = r.midX
        let top = r.minY + r.height * 0.14
        let bottom = r.maxY - r.height * 0.1
        // left page
        p.move(to: CGPoint(x: midX, y: top + r.height * 0.06))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: top),
                       control: CGPoint(x: r.minX + r.width * 0.22, y: top - r.height * 0.06))
        p.addLine(to: CGPoint(x: r.minX, y: bottom - r.height * 0.08))
        p.addQuadCurve(to: CGPoint(x: midX, y: bottom),
                       control: CGPoint(x: r.minX + r.width * 0.24, y: bottom - r.height * 0.12))
        p.closeSubpath()
        // right page
        p.move(to: CGPoint(x: midX, y: top + r.height * 0.06))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: top),
                       control: CGPoint(x: r.maxX - r.width * 0.22, y: top - r.height * 0.06))
        p.addLine(to: CGPoint(x: r.maxX, y: bottom - r.height * 0.08))
        p.addQuadCurve(to: CGPoint(x: midX, y: bottom),
                       control: CGPoint(x: r.maxX - r.width * 0.24, y: bottom - r.height * 0.12))
        p.closeSubpath()
        return p
    }
}

/// Display shelf with three items.
struct ShelfShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let shelfY = r.minY + r.height * 0.62
        // shelf board
        p.addRect(CGRect(x: r.minX, y: shelfY, width: r.width, height: r.height * 0.1))
        // legs
        p.addRect(CGRect(x: r.minX + r.width * 0.08, y: shelfY + r.height * 0.1,
                         width: r.width * 0.08, height: r.height * 0.24))
        p.addRect(CGRect(x: r.maxX - r.width * 0.16, y: shelfY + r.height * 0.1,
                         width: r.width * 0.08, height: r.height * 0.24))
        // small diamond
        p.move(to: CGPoint(x: r.minX + r.width * 0.22, y: shelfY))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.34, y: shelfY - r.height * 0.28))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.46, y: shelfY))
        p.closeSubpath()
        // small square
        p.addRect(CGRect(x: r.minX + r.width * 0.56, y: shelfY - r.height * 0.3,
                         width: r.width * 0.26, height: r.height * 0.3))
        return p
    }
}

/// Three stacked rounded bars (More).
struct MoreBarsShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let barH = r.height * 0.14
        for i in 0..<3 {
            let y = r.minY + r.height * (0.18 + 0.28 * CGFloat(i))
            let inset = CGFloat(i) * r.width * 0.12
            p.addRoundedRect(in: CGRect(x: r.minX + inset * 0.5, y: y,
                                        width: r.width - inset, height: barH),
                             cornerSize: CGSize(width: barH / 2, height: barH / 2))
        }
        return p
    }
}

struct ChevronShape: Shape {
    var pointingLeft: Bool

    func path(in r: CGRect) -> Path {
        var p = Path()
        if pointingLeft {
            p.move(to: CGPoint(x: r.maxX - r.width * 0.2, y: r.minY))
            p.addLine(to: CGPoint(x: r.minX + r.width * 0.2, y: r.midY))
            p.addLine(to: CGPoint(x: r.maxX - r.width * 0.2, y: r.maxY))
        } else {
            p.move(to: CGPoint(x: r.minX + r.width * 0.2, y: r.minY))
            p.addLine(to: CGPoint(x: r.maxX - r.width * 0.2, y: r.midY))
            p.addLine(to: CGPoint(x: r.minX + r.width * 0.2, y: r.maxY))
        }
        return p
    }
}

struct CrossShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let inset: CGFloat = r.width * 0.18
        p.move(to: CGPoint(x: r.minX + inset, y: r.minY + inset))
        p.addLine(to: CGPoint(x: r.maxX - inset, y: r.maxY - inset))
        p.move(to: CGPoint(x: r.maxX - inset, y: r.minY + inset))
        p.addLine(to: CGPoint(x: r.minX + inset, y: r.maxY - inset))
        return p
    }
}

struct HeartShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width
        let h = r.height
        p.move(to: CGPoint(x: r.minX + w * 0.5, y: r.minY + h * 0.92))
        p.addCurve(to: CGPoint(x: r.minX, y: r.minY + h * 0.3),
                   control1: CGPoint(x: r.minX + w * 0.16, y: r.minY + h * 0.68),
                   control2: CGPoint(x: r.minX, y: r.minY + h * 0.5))
        p.addArc(center: CGPoint(x: r.minX + w * 0.25, y: r.minY + h * 0.3),
                 radius: w * 0.25,
                 startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        p.addArc(center: CGPoint(x: r.minX + w * 0.75, y: r.minY + h * 0.3),
                 radius: w * 0.25,
                 startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        p.addCurve(to: CGPoint(x: r.minX + w * 0.5, y: r.minY + h * 0.92),
                   control1: CGPoint(x: r.maxX, y: r.minY + h * 0.5),
                   control2: CGPoint(x: r.minX + w * 0.84, y: r.minY + h * 0.68))
        p.closeSubpath()
        return p
    }
}

struct LockShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let bodyTop = r.minY + r.height * 0.45
        p.addRoundedRect(in: CGRect(x: r.minX + r.width * 0.12, y: bodyTop,
                                    width: r.width * 0.76, height: r.height * 0.5),
                         cornerSize: CGSize(width: r.width * 0.1, height: r.width * 0.1))
        // shackle
        p.move(to: CGPoint(x: r.minX + r.width * 0.3, y: bodyTop))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.3, y: r.minY + r.height * 0.3))
        p.addArc(center: CGPoint(x: r.midX, y: r.minY + r.height * 0.3),
                 radius: r.width * 0.2,
                 startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.7, y: bodyTop))
        return p
    }
}

struct CheckShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX + r.width * 0.15, y: r.midY + r.height * 0.05))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.4, y: r.maxY - r.height * 0.2))
        p.addLine(to: CGPoint(x: r.maxX - r.width * 0.12, y: r.minY + r.height * 0.22))
        return p
    }
}

/// Round medal with a ribbon V at the bottom.
struct MedalShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.minY + r.height * 0.38)
        let radius = r.width * 0.3
        p.addEllipse(in: CGRect(x: c.x - radius, y: c.y - radius, width: radius * 2, height: radius * 2))
        // ribbon
        p.move(to: CGPoint(x: c.x - radius * 0.7, y: c.y + radius * 0.6))
        p.addLine(to: CGPoint(x: r.midX - r.width * 0.18, y: r.maxY - r.height * 0.05))
        p.addLine(to: CGPoint(x: r.midX, y: r.maxY - r.height * 0.2))
        p.addLine(to: CGPoint(x: r.midX + r.width * 0.18, y: r.maxY - r.height * 0.05))
        p.addLine(to: CGPoint(x: c.x + radius * 0.7, y: c.y + radius * 0.6))
        return p
    }
}

/// Two overlapping squares (ghost/previous-state toggle).
struct GhostLayersShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let s = r.width * 0.62
        p.addRect(CGRect(x: r.minX + r.width * 0.05, y: r.minY + r.height * 0.33, width: s, height: s))
        p.addRect(CGRect(x: r.minX + r.width * 0.33, y: r.minY + r.height * 0.05, width: s, height: s))
        return p
    }
}

/// Circular arrow (rotate badge).
struct RotateArrowShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY)
        let radius = min(r.width, r.height) * 0.36
        p.addArc(center: c, radius: radius,
                 startAngle: .degrees(-40), endAngle: .degrees(210), clockwise: false)
        // arrowhead at the -40 end
        let tip = CGPoint(x: c.x + radius * cos(-40 * .pi / 180),
                          y: c.y + radius * sin(-40 * .pi / 180))
        p.move(to: CGPoint(x: tip.x - radius * 0.42, y: tip.y - radius * 0.1))
        p.addLine(to: tip)
        p.addLine(to: CGPoint(x: tip.x - radius * 0.05, y: tip.y - radius * 0.5))
        return p
    }
}

/// Two half-arrows around a dashed axis (flip badge).
struct FlipArrowShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        // axis
        p.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.08))
        p.addLine(to: CGPoint(x: r.midX, y: r.maxY - r.height * 0.08))
        // left arc arrow
        p.move(to: CGPoint(x: r.midX - r.width * 0.08, y: r.minY + r.height * 0.24))
        p.addQuadCurve(to: CGPoint(x: r.midX - r.width * 0.08, y: r.maxY - r.height * 0.24),
                       control: CGPoint(x: r.minX - r.width * 0.05, y: r.midY))
        // arrowhead
        p.move(to: CGPoint(x: r.midX - r.width * 0.26, y: r.maxY - r.height * 0.3))
        p.addLine(to: CGPoint(x: r.midX - r.width * 0.08, y: r.maxY - r.height * 0.24))
        p.addLine(to: CGPoint(x: r.midX - r.width * 0.22, y: r.maxY - r.height * 0.12))
        // right arc arrow
        p.move(to: CGPoint(x: r.midX + r.width * 0.08, y: r.maxY - r.height * 0.24))
        p.addQuadCurve(to: CGPoint(x: r.midX + r.width * 0.08, y: r.minY + r.height * 0.24),
                       control: CGPoint(x: r.maxX + r.width * 0.05, y: r.midY))
        p.move(to: CGPoint(x: r.midX + r.width * 0.26, y: r.minY + r.height * 0.3))
        p.addLine(to: CGPoint(x: r.midX + r.width * 0.08, y: r.minY + r.height * 0.24))
        p.addLine(to: CGPoint(x: r.midX + r.width * 0.22, y: r.minY + r.height * 0.12))
        return p
    }
}

/// Simple gear made of a circle and radial teeth.
struct GearShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY)
        let outer = min(r.width, r.height) * 0.32
        p.addEllipse(in: CGRect(x: c.x - outer, y: c.y - outer, width: outer * 2, height: outer * 2))
        let inner = outer * 0.42
        p.addEllipse(in: CGRect(x: c.x - inner, y: c.y - inner, width: inner * 2, height: inner * 2))
        for i in 0..<8 {
            let a = CGFloat(i) * .pi / 4
            let from = CGPoint(x: c.x + cos(a) * outer, y: c.y + sin(a) * outer)
            let to = CGPoint(x: c.x + cos(a) * outer * 1.42, y: c.y + sin(a) * outer * 1.42)
            p.move(to: from)
            p.addLine(to: to)
        }
        return p
    }
}

/// Bar-chart glyph for statistics.
struct StatBarsShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let heights: [CGFloat] = [0.38, 0.62, 0.5, 0.82]
        let barW = r.width * 0.16
        for (i, h) in heights.enumerated() {
            let x = r.minX + CGFloat(i) * r.width * 0.22 + r.width * 0.06
            p.addRoundedRect(in: CGRect(x: x, y: r.maxY - r.height * h,
                                        width: barW, height: r.height * h),
                             cornerSize: CGSize(width: 2, height: 2))
        }
        return p
    }
}

/// Shield with a document line for privacy.
struct PrivacyShieldShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.midX, y: r.minY + r.height * 0.06))
        p.addLine(to: CGPoint(x: r.maxX - r.width * 0.12, y: r.minY + r.height * 0.22))
        p.addLine(to: CGPoint(x: r.maxX - r.width * 0.18, y: r.minY + r.height * 0.66))
        p.addQuadCurve(to: CGPoint(x: r.midX, y: r.maxY - r.height * 0.05),
                       control: CGPoint(x: r.maxX - r.width * 0.28, y: r.maxY - r.height * 0.14))
        p.addQuadCurve(to: CGPoint(x: r.minX + r.width * 0.18, y: r.minY + r.height * 0.66),
                       control: CGPoint(x: r.minX + r.width * 0.28, y: r.maxY - r.height * 0.14))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.12, y: r.minY + r.height * 0.22))
        p.closeSubpath()
        return p
    }
}

/// Circular refresh arrows (reset).
struct ResetLoopShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: r.midX, y: r.midY)
        let radius = min(r.width, r.height) * 0.34
        p.addArc(center: c, radius: radius,
                 startAngle: .degrees(20), endAngle: .degrees(300), clockwise: false)
        let a: CGFloat = 300 * .pi / 180
        let tip = CGPoint(x: c.x + radius * cos(a), y: c.y + radius * sin(a))
        p.move(to: CGPoint(x: tip.x - radius * 0.5, y: tip.y - radius * 0.12))
        p.addLine(to: tip)
        p.addLine(to: CGPoint(x: tip.x - radius * 0.1, y: tip.y - radius * 0.55))
        return p
    }
}

/// Classic crane silhouette used on the loading screen and empty states.
struct CraneSilhouetteShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width
        let h = r.height
        func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: r.minX + x * w, y: r.minY + y * h)
        }
        // body
        p.move(to: P(0.42, 0.52))
        p.addLine(to: P(0.60, 0.44))
        p.addLine(to: P(0.68, 0.62))
        p.addLine(to: P(0.52, 0.78))
        p.addLine(to: P(0.38, 0.68))
        p.closeSubpath()
        // left wing
        p.move(to: P(0.44, 0.5))
        p.addLine(to: P(0.12, 0.18))
        p.addLine(to: P(0.36, 0.62))
        p.closeSubpath()
        // right wing
        p.move(to: P(0.58, 0.46))
        p.addLine(to: P(0.92, 0.2))
        p.addLine(to: P(0.66, 0.6))
        p.closeSubpath()
        // neck + head
        p.move(to: P(0.42, 0.54))
        p.addLine(to: P(0.2, 0.36))
        p.addLine(to: P(0.16, 0.28))
        p.addLine(to: P(0.24, 0.3))
        p.addLine(to: P(0.46, 0.5))
        p.closeSubpath()
        // beak
        p.move(to: P(0.16, 0.28))
        p.addLine(to: P(0.08, 0.26))
        p.addLine(to: P(0.18, 0.33))
        p.closeSubpath()
        // tail
        p.move(to: P(0.64, 0.62))
        p.addLine(to: P(0.88, 0.78))
        p.addLine(to: P(0.6, 0.74))
        p.closeSubpath()
        return p
    }
}

// MARK: - Icon wrapper view

struct CraftIcon<S: Shape>: View {
    let shape: S
    var size: CGFloat
    var color: Color
    var lineWidth: CGFloat = 1.8
    var filled: Bool = false

    var body: some View {
        Group {
            if filled {
                shape.fill(color)
            } else {
                shape.stroke(color, style: StrokeStyle(lineWidth: lineWidth,
                                                       lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: size, height: size)
    }
}
