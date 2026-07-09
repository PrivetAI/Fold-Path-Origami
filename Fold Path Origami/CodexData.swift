import Foundation
import CoreGraphics

// MARK: - Folds Codex: core techniques and classic bases

let codexEntries: [CodexEntry] = [

    CodexEntry(
        id: "valley",
        name: "Valley Fold",
        kind: "Technique",
        summary: "The paper folds toward you, forming a V-shaped valley.",
        detail: "The valley fold is the single most common move in origami. The crease line is drawn as a dashed line. Fold the paper toward yourself so the two halves rise up like the walls of a valley, then flatten the crease with a firm stroke of your thumb.",
        panels: [
            panel("A dashed line marks the valley crease.",
                  faces: [face(sheetSquare)],
                  marks: [valley(0.06, 0.5, 0.94, 0.5)],
                  arrows: [arrow(0.5, 0.88, 0.5, 0.14, bow: 0.3)]),
            panel("The lower half folds up and toward you.",
                  faces: [face([0.06, 0.5, 0.94, 0.5, 0.94, 0.86, 0.06, 0.86], 0.1),
                          face([0.06, 0.5, 0.94, 0.5, 0.94, 0.2, 0.06, 0.2], 0.25)])
        ]),

    CodexEntry(
        id: "mountain",
        name: "Mountain Fold",
        kind: "Technique",
        summary: "The paper folds away from you, forming a mountain ridge.",
        detail: "The mirror image of the valley fold: the crease is drawn as a dash-dot line and the paper folds away from you, leaving a ridge like a mountain peak. Tip: it is often easier to turn the paper over, make a valley fold, and turn it back.",
        panels: [
            panel("A dash-dot line marks the mountain crease.",
                  faces: [face(sheetSquare)],
                  marks: [mountain(0.06, 0.5, 0.94, 0.5)],
                  arrows: [arrow(0.5, 0.86, 0.5, 0.3, bow: -0.28)]),
            panel("The lower half disappears behind the sheet.",
                  faces: [face([0.06, 0.14, 0.94, 0.14, 0.94, 0.5, 0.06, 0.5], 0.1),
                          face([0.1, 0.5, 0.9, 0.5, 0.9, 0.6, 0.1, 0.6], 0.4, back: true)])
        ]),

    CodexEntry(
        id: "reverse",
        name: "Inside Reverse Fold",
        kind: "Technique",
        summary: "A point is pushed down between its own layers and re-emerges at a new angle.",
        detail: "Used to make heads, tails, feet and beaks. Pre-crease where you want the point to bend. Open the two layers slightly, push the point down between them so the spine of the point reverses direction, and flatten. The point now travels inside the layers and exits at the new angle.",
        panels: [
            panel("Pre-crease the point at the target angle.",
                  faces: [face([0.1, 0.7, 0.9, 0.7, 0.5, 0.25], 0.15)],
                  marks: [valley(0.34, 0.43, 0.5, 0.55), crease(0.5, 0.25, 0.5, 0.55)],
                  arrows: [arrow(0.5, 0.28, 0.3, 0.42, bow: 0.14)]),
            panel("Push the tip down between the layers.",
                  faces: [face([0.1, 0.7, 0.9, 0.7, 0.5, 0.25], 0.15),
                          face([0.34, 0.43, 0.5, 0.55, 0.3, 0.62], 0.3)],
                  arrows: [arrow(0.44, 0.36, 0.34, 0.52, bow: -0.1)]),
            panel("The point exits at the new angle.",
                  faces: [face([0.24, 0.7, 0.9, 0.7, 0.55, 0.3], 0.15),
                          face([0.4, 0.48, 0.16, 0.34, 0.22, 0.28, 0.46, 0.42], 0.3)])
        ]),

    CodexEntry(
        id: "squash",
        name: "Squash Fold",
        kind: "Technique",
        summary: "A flap is opened from inside and pressed flat, symmetrically.",
        detail: "Stand the flap upright, slip a finger into its pocket to open it, then press the ridge straight down so the flap flattens evenly to both sides. The result is usually a kite or triangle shape. Keep the ridge centered over the crease beneath for a symmetric squash.",
        panels: [
            panel("Stand the flap up and open its pocket.",
                  faces: [face([0.1, 0.75, 0.9, 0.75, 0.9, 0.45, 0.1, 0.45], 0.1),
                          face([0.35, 0.45, 0.65, 0.45, 0.5, 0.15], 0.3)],
                  arrows: [arrow(0.5, 0.18, 0.5, 0.4, bow: -0.14)]),
            panel("Press the ridge straight down.",
                  faces: [face([0.1, 0.75, 0.9, 0.75, 0.9, 0.45, 0.1, 0.45], 0.1),
                          face([0.3, 0.45, 0.7, 0.45, 0.5, 0.28], 0.3)],
                  marks: [mountain(0.5, 0.28, 0.5, 0.45)],
                  arrows: [arrow(0.5, 0.24, 0.5, 0.42, bow: 0.08)]),
            panel("The flap lies flat and symmetric.",
                  faces: [face([0.1, 0.75, 0.9, 0.75, 0.9, 0.45, 0.1, 0.45], 0.1),
                          face([0.5, 0.2, 0.68, 0.45, 0.5, 0.6, 0.32, 0.45], 0.28)],
                  marks: [crease(0.5, 0.2, 0.5, 0.6)])
        ]),

    CodexEntry(
        id: "petal",
        name: "Petal Fold",
        kind: "Technique",
        summary: "One corner lifts up while both side edges swing in to meet at the middle.",
        detail: "The signature move of the bird base. After pre-creasing (kite folds plus a top fold), lift the bottom corner of the front layer. As it rises, the outer edges travel inward and meet along the center line, and the paper flattens into a long diamond. Work slowly - the paper folds itself once the creases are right.",
        panels: [
            panel("Pre-creased and ready: lift the bottom corner.",
                  faces: [face([0.5, 0.1, 0.85, 0.5, 0.5, 0.9, 0.15, 0.5], 0.15)],
                  marks: [crease(0.5, 0.9, 0.28, 0.62), crease(0.5, 0.9, 0.72, 0.62),
                          crease(0.15, 0.5, 0.85, 0.5)],
                  arrows: [arrow(0.5, 0.88, 0.5, 0.16, bow: 0.32)]),
            panel("The side edges swing in as the corner rises.",
                  faces: [face([0.5, 0.1, 0.85, 0.5, 0.5, 0.9, 0.15, 0.5], 0.15),
                          face([0.5, 0.3, 0.68, 0.55, 0.5, 0.72, 0.32, 0.55], 0.3)],
                  arrows: [arrow(0.26, 0.56, 0.44, 0.6, bow: -0.1),
                           arrow(0.74, 0.56, 0.56, 0.6, bow: 0.1)]),
            panel("Flattened: a long, narrow diamond.",
                  faces: [face([0.5, 0.08, 0.72, 0.5, 0.5, 0.92, 0.28, 0.5], 0.15),
                          face([0.5, 0.08, 0.62, 0.5, 0.5, 0.92, 0.38, 0.5], 0.3)],
                  marks: [crease(0.5, 0.08, 0.5, 0.92)])
        ]),

    CodexEntry(
        id: "kitebase",
        name: "Kite Base",
        kind: "Base",
        summary: "Two edges folded to a diagonal - the simplest of all bases.",
        detail: "Crease one diagonal of the square, then fold the two edges that meet at a corner in to lie along that crease. The result looks like a child's kite. It is the starting point for the swan, many simple birds, and the fish base that follows it.",
        panels: [
            panel("Crease the diagonal, then fold two edges to it.",
                  faces: [face(sheetDiamond)],
                  marks: [crease(0.5, 0.03, 0.5, 0.97),
                          valley(0.5, 0.03, 0.27, 0.26), valley(0.5, 0.03, 0.73, 0.26)],
                  arrows: [arrow(0.1, 0.44, 0.42, 0.28, bow: 0.14),
                           arrow(0.9, 0.44, 0.58, 0.28, bow: -0.14)]),
            panel("The finished kite base.",
                  faces: [face([0.5, 0.03, 0.72, 0.25, 0.5, 0.97, 0.28, 0.25], 0.15),
                          face([0.28, 0.25, 0.5, 0.4, 0.5, 0.03], 0.28),
                          face([0.72, 0.25, 0.5, 0.4, 0.5, 0.03], 0.28)],
                  marks: [crease(0.5, 0.4, 0.5, 0.97)])
        ]),

    CodexEntry(
        id: "fishbase",
        name: "Fish Base",
        kind: "Base",
        summary: "A kite base folded again, with two hidden corners pulled out as fins.",
        detail: "Fold the remaining two edges of a kite base to the center as well. Two corners of paper get trapped at the sides - pull each one out and flatten it into a point. The two free points become fins, wings or ears. Basis of the koi and countless sea creatures.",
        panels: [
            panel("Fold the lower edges in; corners bunch at the sides.",
                  faces: [face([0.5, 0.03, 0.72, 0.25, 0.5, 0.97, 0.28, 0.25], 0.15)],
                  marks: [valley(0.5, 0.97, 0.36, 0.5), valley(0.5, 0.97, 0.64, 0.5)],
                  arrows: [arrow(0.32, 0.6, 0.46, 0.7, bow: -0.12),
                           arrow(0.68, 0.6, 0.54, 0.7, bow: 0.12)]),
            panel("Pull the trapped corners out sideways.",
                  faces: [face([0.5, 0.03, 0.62, 0.2, 0.5, 0.97, 0.38, 0.2], 0.2)],
                  arrows: [arrow(0.44, 0.4, 0.2, 0.42, bow: 0.14),
                           arrow(0.56, 0.4, 0.8, 0.42, bow: -0.14)]),
            panel("The fish base, with two free side points.",
                  faces: [face([0.5, 0.03, 0.62, 0.2, 0.5, 0.97, 0.38, 0.2], 0.2),
                          face([0.4, 0.36, 0.18, 0.4, 0.44, 0.5], 0.3),
                          face([0.6, 0.36, 0.82, 0.4, 0.56, 0.5], 0.3)])
        ]),

    CodexEntry(
        id: "waterbomb",
        name: "Waterbomb Base",
        kind: "Base",
        summary: "The square collapses through an X of creases into a layered triangle.",
        detail: "Crease both diagonals on one side and both halves on the other, then push the side edges inward: the sheet collapses into a flat triangle of four layers. Inflate it later and it becomes the classic paper balloon. Basis of the tulip, the butterfly and the jumping frog's front end.",
        panels: [
            panel("Diagonals one way, halves the other.",
                  faces: [face(sheetSquare)],
                  marks: [crease(0.06, 0.06, 0.94, 0.94), crease(0.94, 0.06, 0.06, 0.94),
                          mountain(0.06, 0.5, 0.94, 0.5)],
                  arrows: [arrow(0.08, 0.5, 0.4, 0.5, bow: -0.14),
                           arrow(0.92, 0.5, 0.6, 0.5, bow: 0.14)]),
            panel("The collapsed base: a four-layer triangle.",
                  faces: [face([0.08, 0.72, 0.92, 0.72, 0.5, 0.22], 0.15),
                          face([0.26, 0.72, 0.74, 0.72, 0.5, 0.4], 0.3)],
                  marks: [crease(0.5, 0.22, 0.5, 0.72)])
        ]),

    CodexEntry(
        id: "birdbase",
        name: "Bird Base",
        kind: "Base",
        summary: "Preliminary base plus two petal folds - gateway to the crane.",
        detail: "Collapse the square into the preliminary base, kite fold the front edges, then petal fold front and back. You end with a slim diamond whose lower half splits into two independent points - future neck and tail - plus two wide flaps for wings. If you can fold a bird base from memory, the whole classical repertoire opens up.",
        panels: [
            panel("Collapse the square into the preliminary base.",
                  faces: [face(sheetDiamond)],
                  marks: [crease(0.5, 0.03, 0.5, 0.97), crease(0.03, 0.5, 0.97, 0.5),
                          mountain(0.26, 0.26, 0.74, 0.74), mountain(0.74, 0.26, 0.26, 0.74)],
                  arrows: [arrow(0.08, 0.55, 0.45, 0.9, bow: -0.18),
                           arrow(0.92, 0.55, 0.55, 0.9, bow: 0.18)]),
            panel("Petal fold the front, then the back.",
                  faces: [face([0.5, 0.1, 0.85, 0.5, 0.5, 0.9, 0.15, 0.5], 0.15)],
                  marks: [crease(0.5, 0.9, 0.28, 0.62), crease(0.5, 0.9, 0.72, 0.62)],
                  arrows: [arrow(0.5, 0.88, 0.5, 0.14, bow: 0.32)]),
            panel("The bird base: split points below, wings above.",
                  faces: [face([0.5, 0.05, 0.78, 0.5, 0.5, 0.95, 0.22, 0.5], 0.15),
                          face([0.5, 0.05, 0.66, 0.5, 0.5, 0.95, 0.34, 0.5], 0.3)],
                  marks: [crease(0.5, 0.5, 0.5, 0.95)])
        ])
]
