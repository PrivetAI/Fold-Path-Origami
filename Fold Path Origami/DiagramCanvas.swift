import SwiftUI

// MARK: - Diagram renderer
// Draws a FoldDiagram into a square area. The side length is ALWAYS passed in
// by the parent (from its GeometryReader) - the Canvas closure's own `size`
// parameter is intentionally ignored for layout math.

struct DiagramView: View {
    let diagram: FoldDiagram
    var ghost: FoldDiagram?
    var mirrored: Bool = false
    let side: CGFloat

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Canvas { ctx, _ in
                let s = side
                if let ghost = ghost {
                    drawGhost(ghost, in: &ctx, side: s)
                }
                drawFaces(diagram.faces, in: &ctx, side: s)
                drawMarks(diagram.marks, in: &ctx, side: s)
                drawArrows(diagram.arrows, in: &ctx, side: s)
            }
            .frame(width: side, height: side)
            .scaleEffect(x: mirrored ? -1 : 1, y: 1)

            badgeView
                .padding(6)
        }
        .frame(width: side, height: side)
    }

    // MARK: Badge (kept outside the Canvas so mirror mode never flips its text)

    @ViewBuilder private var badgeView: some View {
        switch diagram.badge {
        case .none:
            EmptyView()
        case .rotate(let deg):
            HStack(spacing: 4) {
                CraftIcon(shape: RotateArrowShape(), size: 14, color: Washi.indigo, lineWidth: 1.6)
                Text("Rotate \(deg)\u{00B0}")
                    .font(.washiSerif(11))
                    .foregroundColor(Washi.indigo)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Washi.indigoSoft.opacity(0.3)))
        case .flip:
            HStack(spacing: 4) {
                CraftIcon(shape: FlipArrowShape(), size: 14, color: Washi.indigo, lineWidth: 1.4)
                Text("Turn over")
                    .font(.washiSerif(11))
                    .foregroundColor(Washi.indigo)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(Washi.indigoSoft.opacity(0.3)))
        }
    }

    // MARK: Point scaling

    private func scaled(_ p: CGPoint, _ s: CGFloat) -> CGPoint {
        CGPoint(x: p.x * s, y: p.y * s)
    }

    private func polygonPath(_ pts: [CGPoint], side s: CGFloat) -> Path {
        var path = Path()
        guard pts.count >= 3 else { return path }
        path.move(to: scaled(pts[0], s))
        for p in pts.dropFirst() {
            path.addLine(to: scaled(p, s))
        }
        path.closeSubpath()
        return path
    }

    // MARK: Layers

    private func drawGhost(_ g: FoldDiagram, in ctx: inout GraphicsContext, side s: CGFloat) {
        for f in g.faces {
            let path = polygonPath(f.pts, side: s)
            ctx.fill(path, with: .color(Washi.indigoSoft.opacity(0.16)))
            ctx.stroke(path, with: .color(Washi.indigo.opacity(0.35)),
                       style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
        }
    }

    private func drawFaces(_ faces: [PaperFace], in ctx: inout GraphicsContext, side s: CGFloat) {
        for f in faces {
            let path = polygonPath(f.pts, side: s)
            let fill = f.back ? Washi.backTone(f.shade) : Washi.paperTone(f.shade)
            ctx.fill(path, with: .color(fill))
            ctx.stroke(path, with: .color(Washi.ink.opacity(0.85)),
                       style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))
        }
    }

    private func drawMarks(_ marks: [FoldMark], in ctx: inout GraphicsContext, side s: CGFloat) {
        for m in marks {
            var path = Path()
            path.move(to: scaled(m.a, s))
            path.addLine(to: scaled(m.b, s))
            switch m.kind {
            case .valley:
                ctx.stroke(path, with: .color(Washi.indigo),
                           style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [7, 5]))
            case .mountain:
                ctx.stroke(path, with: .color(Washi.moss),
                           style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [8, 4, 2, 4]))
            case .crease:
                ctx.stroke(path, with: .color(Washi.ink.opacity(0.32)),
                           style: StrokeStyle(lineWidth: 1))
            }
        }
    }

    private func drawArrows(_ arrows: [FoldArrow], in ctx: inout GraphicsContext, side s: CGFloat) {
        for a in arrows {
            let p0 = scaled(a.a, s)
            let p1 = scaled(a.b, s)
            let mid = CGPoint(x: (p0.x + p1.x) / 2, y: (p0.y + p1.y) / 2)
            let dx = p1.x - p0.x
            let dy = p1.y - p0.y
            let len = max(sqrt(dx * dx + dy * dy), 0.001)
            // unit perpendicular
            let px = -dy / len
            let py = dx / len
            let control = CGPoint(x: mid.x + px * CGFloat(a.bow) * s,
                                  y: mid.y + py * CGFloat(a.bow) * s)
            var curve = Path()
            curve.move(to: p0)
            curve.addQuadCurve(to: p1, control: control)
            ctx.stroke(curve, with: .color(Washi.terracotta),
                       style: StrokeStyle(lineWidth: 2.2, lineCap: .round))

            // Arrowhead aligned with the curve's end tangent
            let tx = p1.x - control.x
            let ty = p1.y - control.y
            let tlen = max(sqrt(tx * tx + ty * ty), 0.001)
            let ux = tx / tlen
            let uy = ty / tlen
            let headLen: CGFloat = max(7, s * 0.032)
            let backX = p1.x - ux * headLen
            let backY = p1.y - uy * headLen
            let wx = -uy * headLen * 0.55
            let wy = ux * headLen * 0.55
            var head = Path()
            head.move(to: p1)
            head.addLine(to: CGPoint(x: backX + wx, y: backY + wy))
            head.addLine(to: CGPoint(x: backX - wx, y: backY - wy))
            head.closeSubpath()
            ctx.fill(head, with: .color(Washi.terracotta))
        }
    }
}

// MARK: - Small framed diagram (codex panels, thumbnails, shelf items)

struct MiniDiagramView: View {
    let diagram: FoldDiagram
    let side: CGFloat
    var showFrame: Bool = true

    var body: some View {
        DiagramView(diagram: diagram, ghost: nil, mirrored: false, side: side)
            .background(
                Group {
                    if showFrame {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.white.opacity(0.55))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(Washi.grain.opacity(0.4), lineWidth: 1)
                            )
                    }
                }
            )
    }
}
