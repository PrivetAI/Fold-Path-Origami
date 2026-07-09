import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var page = 0
    private let pageCount = 4

    var body: some View {
        ZStack {
            PaperBackground()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button(action: onFinish) {
                        Text("Skip")
                            .font(.washiSerif(15))
                            .foregroundColor(Washi.inkFaint)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.top, 8)
                .padding(.trailing, 8)

                // Scrolls when the page is taller than the space (landscape phones)
                ScrollView(showsIndicators: false) {
                    VStack {
                        Spacer(minLength: 10)
                        pageContent
                            .padding(.horizontal, 30)
                        Spacer(minLength: 10)
                    }
                    .frame(maxWidth: .infinity)
                }
                .frame(maxHeight: .infinity)

                // page dots
                HStack(spacing: 8) {
                    ForEach(0..<pageCount, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Washi.terracotta : Washi.grain.opacity(0.5))
                            .frame(width: i == page ? 22 : 8, height: 8)
                    }
                }
                .animation(.easeOut(duration: 0.2), value: page)
                .padding(.bottom, 22)

                Button(action: {
                    if page < pageCount - 1 {
                        withAnimation(.easeOut(duration: 0.25)) { page += 1 }
                    } else {
                        onFinish()
                    }
                }) {
                    Text(page < pageCount - 1 ? "Continue" : "Start Folding")
                }
                .buttonStyle(WashiPrimaryButtonStyle())
                .padding(.horizontal, 34)
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.light)
    }

    @ViewBuilder private var pageContent: some View {
        switch page {
        case 0:
            onboardingPage(
                illustration: AnyView(
                    CraneSilhouetteShape()
                        .fill(Washi.terracotta)
                        .frame(width: 150, height: 150)
                ),
                title: "Welcome to the Fold",
                text: "Fold Path Origami guides you through real paper models with clear, hand-drawn diagrams - from a three-minute cup to an ember dragon.")
        case 1:
            onboardingPage(
                illustration: AnyView(
                    MiniDiagramView(diagram: craneModel.steps[3].diagram, side: 160, showFrame: false)
                ),
                title: "Read the Lines",
                text: "Dashed lines are valley folds, dash-dot lines are mountain folds, and the curved arrows show where the paper travels. The Codex explains every symbol.")
        case 2:
            onboardingPage(
                illustration: AnyView(
                    HStack(spacing: 12) {
                        MiniDiagramView(diagram: paperCupModel.steps[6].diagram, side: 96, showFrame: false)
                        MiniDiagramView(diagram: dogFaceModel.steps[5].diagram, side: 96, showFrame: false)
                    }
                ),
                title: "Grow Your Shelf",
                text: "Every finished model lands on your paper shelf. Complete models to unlock harder tiers, earn achievements and keep a daily folding streak.")
        default:
            onboardingPage(
                illustration: AnyView(
                    ZStack {
                        Circle()
                            .fill(Washi.creamDeep)
                            .frame(width: 140, height: 140)
                        CraftIcon(shape: GhostLayersShape(), size: 74,
                                  color: Washi.indigo, lineWidth: 2.4)
                    }
                ),
                title: "Fold at Your Pace",
                text: "Step back and forth freely, toggle the ghost overlay to compare with the previous step, and flip on mirror mode if you fold left-handed.")
        }
    }

    private func onboardingPage(illustration: AnyView, title: String, text: String) -> some View {
        VStack(spacing: 24) {
            illustration
                .frame(height: 170)
            Text(title)
                .font(.washiTitle(26))
                .foregroundColor(Washi.ink)
                .multilineTextAlignment(.center)
            Text(text)
                .font(.washiSerif(15))
                .foregroundColor(Washi.inkFaint)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
