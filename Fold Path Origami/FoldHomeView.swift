import SwiftUI

struct FoldHomeView: View {
    @EnvironmentObject var store: FoldStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header

                ForEach(FoldTier.allCases, id: \.rawValue) { tier in
                    tierSection(tier)
                }

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(PaperBackground())
        .navigationBarHidden(true)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Fold Path Origami")
                .font(.washiTitle(30))
                .foregroundColor(Washi.ink)
            Text("Pick a model and fold along, step by step.")
                .font(.washiSerif(14))
                .foregroundColor(Washi.inkFaint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tierSection(_ tier: FoldTier) -> some View {
        let unlocked = store.isUnlocked(tier)
        let models = ModelLibrary.models(in: tier)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Washi.tierColor(tier))
                    .frame(width: 10, height: 10)
                Text(tier.title)
                    .font(.washiTitle(19))
                    .foregroundColor(Washi.ink)
                Spacer()
                Text("\(store.completedCount(in: tier))/\(models.count) folded")
                    .font(.washiSerif(12))
                    .foregroundColor(Washi.inkFaint)
            }

            if unlocked {
                ForEach(models) { model in
                    NavigationLink(destination: ModelDetailView(modelId: model.id)) {
                        ModelRowView(model: model,
                                     timesFolded: store.timesFolded(model.id),
                                     isFavorite: store.save.favorites.contains(model.id))
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            } else {
                lockedCard(tier)
            }
        }
    }

    private func lockedCard(_ tier: FoldTier) -> some View {
        WashiCard {
            HStack(spacing: 14) {
                CraftIcon(shape: LockShape(), size: 26, color: Washi.inkFaint)
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(tier.title) is still folded shut")
                        .font(.washiTitle(15))
                        .foregroundColor(Washi.ink)
                    if let prev = tier.previous {
                        Text("Complete \(FoldStore.unlockRequirement) \(prev.title) models to open this tier.")
                            .font(.washiSerif(13))
                            .foregroundColor(Washi.inkFaint)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

// MARK: - Model row

struct ModelRowView: View {
    let model: OrigamiModel
    let timesFolded: Int
    let isFavorite: Bool

    var body: some View {
        WashiCard(padding: 12) {
            HStack(spacing: 14) {
                MiniDiagramView(diagram: model.finalDiagram, side: 64)

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(model.name)
                            .font(.washiTitle(16))
                            .foregroundColor(Washi.ink)
                        if isFavorite {
                            CraftIcon(shape: HeartShape(), size: 13,
                                      color: Washi.terracotta, filled: true)
                        }
                    }
                    Text("\(model.steps.count) steps  \u{2022}  about \(model.minutes) min")
                        .font(.washiSerif(12))
                        .foregroundColor(Washi.inkFaint)
                    if timesFolded > 0 {
                        HStack(spacing: 5) {
                            CraftIcon(shape: CheckShape(), size: 11,
                                      color: Washi.moss, lineWidth: 2)
                            Text(timesFolded == 1 ? "Folded once" : "Folded \(timesFolded) times")
                                .font(.washiSerif(12))
                                .foregroundColor(Washi.moss)
                        }
                    }
                }
                Spacer(minLength: 0)
                CraftIcon(shape: ChevronShape(pointingLeft: false), size: 14,
                          color: Washi.inkFaint.opacity(0.6), lineWidth: 2)
            }
        }
    }
}

// MARK: - Model detail

struct ModelDetailView: View {
    @EnvironmentObject var store: FoldStore
    let modelId: String
    @State private var showSession = false

    private var model: OrigamiModel {
        ModelLibrary.model(id: modelId) ?? beginnerModels[0]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                GeometryReader { geo in
                    let side = min(geo.size.width, UIScreen.main.bounds.width, 500) * 0.62
                    HStack {
                        Spacer()
                        MiniDiagramView(diagram: model.finalDiagram, side: side)
                        Spacer()
                    }
                }
                .frame(height: min(UIScreen.main.bounds.width, 500) * 0.62 + 8)

                VStack(spacing: 8) {
                    Text(model.name)
                        .font(.washiTitle(26))
                        .foregroundColor(Washi.ink)
                    HStack(spacing: 8) {
                        Text(model.tier.title)
                            .font(.washiSerif(12))
                            .foregroundColor(Washi.card)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Washi.tierColor(model.tier)))
                        Text("\(model.steps.count) steps")
                            .font(.washiSerif(13))
                            .foregroundColor(Washi.inkFaint)
                        Text("about \(model.minutes) min")
                            .font(.washiSerif(13))
                            .foregroundColor(Washi.inkFaint)
                    }
                    Text(model.blurb)
                        .font(.washiSerif(14))
                        .foregroundColor(Washi.inkFaint)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if store.isCompleted(model.id) {
                    HStack(spacing: 6) {
                        CraftIcon(shape: CheckShape(), size: 13, color: Washi.moss, lineWidth: 2.2)
                        Text(store.timesFolded(model.id) == 1
                             ? "You have folded this once."
                             : "You have folded this \(store.timesFolded(model.id)) times.")
                            .font(.washiSerif(13))
                            .foregroundColor(Washi.moss)
                    }
                }

                Button(action: {
                    store.playSound()
                    showSession = true
                }) {
                    Text(store.isCompleted(model.id) ? "Fold Again" : "Start Folding")
                }
                .buttonStyle(WashiPrimaryButtonStyle())
                .padding(.horizontal, 8)

                Button(action: { store.toggleFavorite(model.id) }) {
                    HStack(spacing: 8) {
                        CraftIcon(shape: HeartShape(), size: 16,
                                  color: Washi.terracotta,
                                  filled: store.save.favorites.contains(model.id))
                        Text(store.save.favorites.contains(model.id)
                             ? "Remove from Favorites" : "Add to Favorites")
                            .font(.washiSerif(15))
                            .foregroundColor(Washi.terracotta)
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(PlainButtonStyle())

                Spacer(minLength: 30)
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showSession) {
            FoldSessionView(model: model)
                .environmentObject(store)
        }
    }
}
