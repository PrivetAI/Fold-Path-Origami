import SwiftUI

struct FoldPathLoadingScreen: View {
    @State private var spinning = false

    var body: some View {
        ZStack {
            PaperBackground()
            VStack(spacing: 26) {
                Spacer()
                ZStack {
                    Circle()
                        .fill(Washi.creamDeep)
                        .frame(width: 148, height: 148)
                    CraneSilhouetteShape()
                        .fill(Washi.terracotta)
                        .frame(width: 104, height: 104)
                }
                Text("Fold Path Origami")
                    .font(.washiTitle(28))
                    .foregroundColor(Washi.ink)
                Text("Preparing your paper...")
                    .font(.washiSerif(15))
                    .foregroundColor(Washi.inkFaint)
                Circle()
                    .trim(from: 0.12, to: 1)
                    .stroke(Washi.indigo,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 30, height: 30)
                    .rotationEffect(.degrees(spinning ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false),
                               value: spinning)
                Spacer()
                Spacer()
            }
        }
        .onAppear { spinning = true }
    }
}
