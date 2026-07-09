import SwiftUI

struct FoldSessionView: View {
    @EnvironmentObject var store: FoldStore
    @Environment(\.presentationMode) private var presentationMode
    let model: OrigamiModel

    @State private var stepIndex = 0
    @State private var showGhost = false
    @State private var showCompletion = false

    private var step: FoldStep {
        model.steps[min(max(stepIndex, 0), model.steps.count - 1)]
    }

    private var ghostDiagram: FoldDiagram? {
        guard showGhost, stepIndex > 0 else { return nil }
        return model.steps[stepIndex - 1].diagram
    }

    var body: some View {
        ZStack {
            PaperBackground()

            GeometryReader { geo in
                // iPad-compat clamp: never trust a width wider than the screen.
                let w = min(geo.size.width, UIScreen.main.bounds.width)
                let h = min(geo.size.height, UIScreen.main.bounds.height)
                let landscape = w > h

                VStack(spacing: 0) {
                    headerBar

                    if landscape {
                        HStack(spacing: 12) {
                            diagramArea(maxSide: min(h * 0.66, w * 0.48))
                                .frame(maxWidth: .infinity)
                            ScrollView(showsIndicators: false) {
                                VStack(spacing: 10) {
                                    instructionCard
                                    controls
                                }
                                .padding(.vertical, 4)
                            }
                            .frame(width: w * 0.44)
                        }
                        .padding(.horizontal, 14)
                        .frame(maxHeight: .infinity)
                    } else {
                        // Scrolls on short screens, centers on tall ones.
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 12) {
                                Spacer(minLength: 8)
                                diagramArea(maxSide: min(w - 56, h * 0.44))
                                Spacer(minLength: 8)
                                instructionCard
                                controls
                            }
                            .padding(.horizontal, 16)
                            .frame(minHeight: max(h - 96, 200))
                        }
                    }
                }
                .frame(width: w, height: h)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }

            if showCompletion {
                completionOverlay
            }

            // Achievement toast (RootView's copy is underneath this cover)
            if let text = store.toastText {
                VStack {
                    HStack(spacing: 10) {
                        CraftIcon(shape: MedalShape(), size: 20, color: Washi.card, lineWidth: 1.6)
                        Text(text)
                            .font(.washiSerif(14))
                            .foregroundColor(Washi.card)
                            .lineLimit(2)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Washi.indigo))
                    .shadow(color: Washi.ink.opacity(0.25), radius: 8, x: 0, y: 4)
                    .padding(.top, 8)
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(20)
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: Header

    private var headerBar: some View {
        HStack(spacing: 12) {
            Button(action: { presentationMode.wrappedValue.dismiss() }) {
                CraftIcon(shape: CrossShape(), size: 18, color: Washi.ink, lineWidth: 2.2)
                    .padding(10)
                    .background(Circle().fill(Washi.card))
                    .overlay(Circle().stroke(Washi.grain.opacity(0.4), lineWidth: 1))
            }
            .buttonStyle(PlainButtonStyle())

            VStack(spacing: 1) {
                Text(model.name)
                    .font(.washiTitle(16))
                    .foregroundColor(Washi.ink)
                    .lineLimit(1)
                Text("Step \(step.index) of \(model.steps.count)")
                    .font(.washiSerif(12))
                    .foregroundColor(Washi.inkFaint)
            }
            .frame(maxWidth: .infinity)

            Button(action: {
                showGhost.toggle()
                store.lightHaptic()
            }) {
                CraftIcon(shape: GhostLayersShape(), size: 18,
                          color: showGhost ? Washi.card : Washi.indigo, lineWidth: 1.8)
                    .padding(10)
                    .background(Circle().fill(showGhost ? Washi.indigo : Washi.card))
                    .overlay(Circle().stroke(Washi.grain.opacity(0.4), lineWidth: 1))
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    // MARK: Diagram

    private func diagramArea(maxSide: CGFloat) -> some View {
        let side = max(maxSide, 120)
        return DiagramView(diagram: step.diagram,
                           ghost: ghostDiagram,
                           mirrored: store.save.mirrorMode,
                           side: side)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.5))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Washi.grain.opacity(0.4), lineWidth: 1)
                    )
            )
    }

    // MARK: Instruction

    private var instructionCard: some View {
        WashiCard(padding: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(step.text)
                    .font(.washiSerif(15))
                    .foregroundColor(Washi.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if let tip = step.tip {
                    HStack(alignment: .top, spacing: 8) {
                        Rectangle()
                            .fill(Washi.moss)
                            .frame(width: 3)
                            .cornerRadius(1.5)
                        Text("Tip: \(tip)")
                            .font(.washiItalic(13))
                            .foregroundColor(Washi.moss)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Controls

    private var controls: some View {
        VStack(spacing: 10) {
            stepScrubber

            HStack(spacing: 12) {
                Button(action: goPrevious) {
                    HStack(spacing: 6) {
                        CraftIcon(shape: ChevronShape(pointingLeft: true), size: 13,
                                  color: stepIndex == 0 ? Washi.inkFaint.opacity(0.4) : Washi.indigo,
                                  lineWidth: 2.2)
                        Text("Back")
                            .font(.washiTitle(15))
                            .foregroundColor(stepIndex == 0 ? Washi.inkFaint.opacity(0.4) : Washi.indigo)
                    }
                    .padding(.vertical, 13)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Washi.card)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Washi.grain.opacity(0.5), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PlainButtonStyle())
                .disabled(stepIndex == 0)

                if stepIndex < model.steps.count - 1 {
                    Button(action: goNext) {
                        HStack(spacing: 6) {
                            Text("Next Fold")
                            CraftIcon(shape: ChevronShape(pointingLeft: false), size: 13,
                                      color: Washi.card, lineWidth: 2.2)
                        }
                    }
                    .buttonStyle(WashiPrimaryButtonStyle(color: Washi.indigo))
                } else {
                    Button(action: completeFold) {
                        HStack(spacing: 8) {
                            CraftIcon(shape: CheckShape(), size: 15, color: Washi.card, lineWidth: 2.4)
                            Text("Mark Complete")
                        }
                    }
                    .buttonStyle(WashiPrimaryButtonStyle(color: Washi.moss))
                }
            }
        }
        .padding(.bottom, 12)
    }

    private var stepScrubber: some View {
        HStack(spacing: 5) {
            ForEach(0..<model.steps.count, id: \.self) { i in
                Button(action: {
                    if i != stepIndex {
                        stepIndex = i
                        store.viewedStep()
                        store.lightHaptic()
                    }
                }) {
                    Capsule()
                        .fill(i == stepIndex ? Washi.terracotta
                              : (i < stepIndex ? Washi.terracottaSoft : Washi.grain.opacity(0.45)))
                        .frame(width: i == stepIndex ? 18 : 10, height: 7)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.easeOut(duration: 0.18), value: stepIndex)
    }

    // MARK: Actions

    private func goNext() {
        guard stepIndex < model.steps.count - 1 else { return }
        stepIndex += 1
        store.viewedStep()
        store.lightHaptic()
        store.playSound(1104)
    }

    private func goPrevious() {
        guard stepIndex > 0 else { return }
        stepIndex -= 1
        store.viewedStep()
        store.lightHaptic()
    }

    private func completeFold() {
        store.completeModel(model.id)
        withAnimation(.easeOut(duration: 0.3)) {
            showCompletion = true
        }
    }

    // MARK: Completion overlay (ZStack, not a nested navigation push)

    private var completionOverlay: some View {
        ZStack {
            Washi.ink.opacity(0.45).ignoresSafeArea()

            WashiCard(padding: 24) {
                VStack(spacing: 16) {
                    MiniDiagramView(diagram: model.finalDiagram, side: 150, showFrame: false)
                    Text("Beautifully folded!")
                        .font(.washiTitle(22))
                        .foregroundColor(Washi.ink)
                    Text("\(model.name) has been added to your paper shelf.")
                        .font(.washiSerif(14))
                        .foregroundColor(Washi.inkFaint)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    if store.timesFolded(model.id) > 1 {
                        Text("Folded \(store.timesFolded(model.id)) times now.")
                            .font(.washiItalic(13))
                            .foregroundColor(Washi.moss)
                    }
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Text("Done")
                    }
                    .buttonStyle(WashiPrimaryButtonStyle())

                    Button(action: {
                        withAnimation(.easeIn(duration: 0.2)) {
                            showCompletion = false
                        }
                        stepIndex = 0
                    }) {
                        Text("Fold It Again")
                            .font(.washiSerif(15))
                            .foregroundColor(Washi.indigo)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .frame(maxWidth: 340)
            }
            .padding(.horizontal, 30)
        }
        .transition(.opacity)
    }
}
