import SwiftUI

struct CodexView: View {
    @EnvironmentObject var store: FoldStore

    private var techniques: [CodexEntry] { codexEntries.filter { $0.kind == "Technique" } }
    private var bases: [CodexEntry] { codexEntries.filter { $0.kind == "Base" } }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Folds Codex")
                        .font(.washiTitle(30))
                        .foregroundColor(Washi.ink)
                    Text("The language of origami: \(store.save.codexRead.count) of \(codexEntries.count) entries studied.")
                        .font(.washiSerif(14))
                        .foregroundColor(Washi.inkFaint)
                }

                SectionHeading(text: "Techniques")
                ForEach(techniques) { entry in
                    codexRow(entry)
                }

                SectionHeading(text: "Classic Bases")
                ForEach(bases) { entry in
                    codexRow(entry)
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(PaperBackground())
        .navigationBarHidden(true)
    }

    private func codexRow(_ entry: CodexEntry) -> some View {
        NavigationLink(destination: CodexDetailView(entry: entry)) {
            WashiCard(padding: 12) {
                HStack(spacing: 14) {
                    MiniDiagramView(diagram: entry.panels[entry.panels.count - 1].diagram, side: 58)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            Text(entry.name)
                                .font(.washiTitle(16))
                                .foregroundColor(Washi.ink)
                            if store.save.codexRead.contains(entry.id) {
                                CraftIcon(shape: CheckShape(), size: 11,
                                          color: Washi.moss, lineWidth: 2)
                            }
                        }
                        Text(entry.summary)
                            .font(.washiSerif(12))
                            .foregroundColor(Washi.inkFaint)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    CraftIcon(shape: ChevronShape(pointingLeft: false), size: 14,
                              color: Washi.inkFaint.opacity(0.6), lineWidth: 2)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Codex detail

struct CodexDetailView: View {
    @EnvironmentObject var store: FoldStore
    let entry: CodexEntry

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(entry.kind.uppercased())
                        .font(.washiSerif(11))
                        .foregroundColor(Washi.terracotta)
                        .kerning(1.5)
                    Text(entry.name)
                        .font(.washiTitle(28))
                        .foregroundColor(Washi.ink)
                    Text(entry.summary)
                        .font(.washiItalic(15))
                        .foregroundColor(Washi.inkFaint)
                        .fixedSize(horizontal: false, vertical: true)
                }

                GeometryReader { geo in
                    let w = min(geo.size.width, UIScreen.main.bounds.width, 700)
                    let side = min((w - CGFloat(entry.panels.count - 1) * 12) / CGFloat(entry.panels.count),
                                   w * 0.6)
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(0..<entry.panels.count, id: \.self) { i in
                            VStack(spacing: 6) {
                                MiniDiagramView(diagram: entry.panels[i].diagram, side: max(side, 80))
                                Text(entry.panels[i].caption)
                                    .font(.washiSerif(11))
                                    .foregroundColor(Washi.inkFaint)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
                .frame(height: panelBlockHeight)

                WashiCard {
                    Text(entry.detail)
                        .font(.washiSerif(15))
                        .foregroundColor(Washi.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Spacer(minLength: 30)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            store.markCodexRead(entry.id)
        }
    }

    private var panelBlockHeight: CGFloat {
        let w = min(UIScreen.main.bounds.width - 32, 700)
        let side = max(min((w - CGFloat(entry.panels.count - 1) * 12) / CGFloat(entry.panels.count),
                           w * 0.6), 80)
        return side + 58
    }
}
