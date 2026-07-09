import Foundation
import CoreGraphics

// MARK: - Core diagram data types (pure data, no UI imports)

enum FoldTier: Int, CaseIterable, Codable, Comparable {
    case beginner = 0
    case intermediate = 1
    case advanced = 2
    case expert = 3

    var title: String {
        switch self {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        case .expert: return "Expert"
        }
    }

    var previous: FoldTier? {
        FoldTier(rawValue: rawValue - 1)
    }

    static func < (lhs: FoldTier, rhs: FoldTier) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

enum MarkKind {
    case valley    // dashed line
    case mountain  // dash-dot line
    case crease    // thin solid, existing crease
}

/// A flat paper region drawn as a filled polygon.
struct PaperFace {
    let pts: [CGPoint]   // normalized 0...1 coordinates
    let shade: Double    // 0 = base front tone, higher = darker stacked layer
    let back: Bool       // true = reverse (colored) side of the paper is showing
}

/// A fold indication line on the paper.
struct FoldMark {
    let a: CGPoint
    let b: CGPoint
    let kind: MarkKind
}

/// A curved arrow showing the direction of a fold.
struct FoldArrow {
    let a: CGPoint       // start (moving corner / edge)
    let b: CGPoint       // end (destination)
    let bow: Double      // perpendicular bulge amount; sign flips the side
}

enum StepBadge {
    case none
    case rotate(Int)     // degrees, display only
    case flip            // turn the model over
}

/// One renderable diagram frame.
struct FoldDiagram {
    let faces: [PaperFace]
    let marks: [FoldMark]
    let arrows: [FoldArrow]
    let badge: StepBadge
}

/// One instruction step of a model.
struct FoldStep {
    let index: Int
    let text: String
    let tip: String?
    let diagram: FoldDiagram
}

struct OrigamiModel: Identifiable {
    let id: String
    let name: String
    let blurb: String
    let tier: FoldTier
    let minutes: Int
    let steps: [FoldStep]

    var finalDiagram: FoldDiagram {
        steps.last?.diagram ?? FoldDiagram(faces: [], marks: [], arrows: [], badge: .none)
    }
}

/// A captioned mini-diagram panel used by the Folds Codex.
struct CodexPanel {
    let caption: String
    let diagram: FoldDiagram
}

struct CodexEntry: Identifiable {
    let id: String
    let name: String
    let kind: String        // "Technique" or "Base"
    let summary: String
    let detail: String
    let panels: [CodexPanel]
}

// MARK: - Authoring helpers

func pt(_ x: Double, _ y: Double) -> CGPoint {
    CGPoint(x: x, y: y)
}

/// Build a face from a flat coordinate list [x0, y0, x1, y1, ...].
func face(_ c: [Double], _ shade: Double = 0, back: Bool = false) -> PaperFace {
    var pts: [CGPoint] = []
    var i = 0
    while i + 1 < c.count {
        pts.append(CGPoint(x: c[i], y: c[i + 1]))
        i += 2
    }
    return PaperFace(pts: pts, shade: shade, back: back)
}

func valley(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> FoldMark {
    FoldMark(a: pt(x1, y1), b: pt(x2, y2), kind: .valley)
}

func mountain(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> FoldMark {
    FoldMark(a: pt(x1, y1), b: pt(x2, y2), kind: .mountain)
}

func crease(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> FoldMark {
    FoldMark(a: pt(x1, y1), b: pt(x2, y2), kind: .crease)
}

func arrow(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, bow: Double = 0.22) -> FoldArrow {
    FoldArrow(a: pt(x1, y1), b: pt(x2, y2), bow: bow)
}

func fstep(_ index: Int,
           _ text: String,
           tip: String? = nil,
           faces: [PaperFace],
           marks: [FoldMark] = [],
           arrows: [FoldArrow] = [],
           badge: StepBadge = .none) -> FoldStep {
    FoldStep(index: index,
             text: text,
             tip: tip,
             diagram: FoldDiagram(faces: faces, marks: marks, arrows: arrows, badge: badge))
}

func panel(_ caption: String,
           faces: [PaperFace],
           marks: [FoldMark] = [],
           arrows: [FoldArrow] = [],
           badge: StepBadge = .none) -> CodexPanel {
    CodexPanel(caption: caption,
               diagram: FoldDiagram(faces: faces, marks: marks, arrows: arrows, badge: badge))
}

// MARK: - Frequently used base shapes

/// Full square sheet.
let sheetSquare: [Double] = [0.06, 0.06, 0.94, 0.06, 0.94, 0.94, 0.06, 0.94]

/// Square standing on a corner (diamond orientation).
let sheetDiamond: [Double] = [0.5, 0.03, 0.97, 0.5, 0.5, 0.97, 0.03, 0.5]
