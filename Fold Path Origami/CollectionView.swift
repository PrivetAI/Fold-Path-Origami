import SwiftUI

struct CollectionView: View {
    @EnvironmentObject var store: FoldStore

    @State private var tierFilter: FoldTier? = nil
    @State private var favoritesOnly = false

    private var filteredModels: [OrigamiModel] {
        ModelLibrary.all.filter { model in
            if let tier = tierFilter, model.tier != tier { return false }
            if favoritesOnly && !store.save.favorites.contains(model.id) { return false }
            return true
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Paper Shelf")
                        .font(.washiTitle(30))
                        .foregroundColor(Washi.ink)
                    Text("\(store.distinctModelsFolded) of \(ModelLibrary.all.count) models folded and on display.")
                        .font(.washiSerif(14))
                        .foregroundColor(Washi.inkFaint)
                }

                filterBar

                shelfGrid

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(PaperBackground())
        .navigationBarHidden(true)
    }

    // MARK: Filters

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(label: "All", active: tierFilter == nil && !favoritesOnly) {
                    tierFilter = nil
                    favoritesOnly = false
                }
                filterChip(label: "Favorites", active: favoritesOnly) {
                    favoritesOnly.toggle()
                }
                ForEach(FoldTier.allCases, id: \.rawValue) { tier in
                    filterChip(label: tier.title, active: tierFilter == tier) {
                        tierFilter = (tierFilter == tier) ? nil : tier
                    }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func filterChip(label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            action()
            store.lightHaptic()
        }) {
            Text(label)
                .font(.washiSerif(13))
                .foregroundColor(active ? Washi.card : Washi.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule().fill(active ? Washi.indigo : Washi.card)
                        .overlay(Capsule().stroke(Washi.grain.opacity(0.5), lineWidth: 1))
                )
        }
        .buttonStyle(PlainButtonStyle())
    }

    // MARK: Shelf

    private var shelfGrid: some View {
        let models = filteredModels
        let rows: [[OrigamiModel]] = stride(from: 0, to: models.count, by: 2).map {
            Array(models[$0..<min($0 + 2, models.count)])
        }

        return VStack(spacing: 6) {
            if models.isEmpty {
                WashiCard {
                    VStack(spacing: 10) {
                        CraneSilhouetteShape()
                            .fill(Washi.grain.opacity(0.5))
                            .frame(width: 70, height: 70)
                        Text(favoritesOnly
                             ? "No favorites yet. Tap the heart on any model."
                             : "Nothing here yet.")
                            .font(.washiSerif(14))
                            .foregroundColor(Washi.inkFaint)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                }
            } else {
                ForEach(0..<rows.count, id: \.self) { r in
                    shelfRow(rows[r])
                }
            }
        }
    }

    private func shelfRow(_ models: [OrigamiModel]) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 14) {
                ForEach(models) { model in
                    shelfItem(model)
                }
                if models.count == 1 {
                    Spacer()
                        .frame(maxWidth: .infinity)
                }
            }
            // Shelf board
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(
                    LinearGradient(colors: [Washi.grain, Washi.grain.opacity(0.6)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .frame(height: 9)
                .shadow(color: Washi.ink.opacity(0.15), radius: 3, x: 0, y: 3)
        }
        .padding(.bottom, 16)
    }

    private func shelfItem(_ model: OrigamiModel) -> some View {
        let folded = store.isCompleted(model.id)
        let isFav = store.save.favorites.contains(model.id)

        return VStack(spacing: 6) {
            ZStack(alignment: .topTrailing) {
                if folded {
                    MiniDiagramView(diagram: model.finalDiagram, side: 108, showFrame: false)
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Washi.grain.opacity(0.7),
                                    style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
                        VStack(spacing: 6) {
                            CraftIcon(shape: FoldedSheetShape(), size: 30,
                                      color: Washi.grain.opacity(0.8))
                            Text("Not folded")
                                .font(.washiSerif(11))
                                .foregroundColor(Washi.inkFaint.opacity(0.7))
                        }
                    }
                    .frame(width: 108, height: 108)
                }

                if isFav {
                    CraftIcon(shape: HeartShape(), size: 15,
                              color: Washi.terracotta, filled: true)
                        .padding(4)
                }
            }

            Text(model.name)
                .font(.washiTitle(13))
                .foregroundColor(folded ? Washi.ink : Washi.inkFaint.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            HStack(spacing: 4) {
                Circle()
                    .fill(Washi.tierColor(model.tier))
                    .frame(width: 7, height: 7)
                Text(folded
                     ? (store.timesFolded(model.id) == 1 ? "folded once"
                        : "folded \(store.timesFolded(model.id))x")
                     : model.tier.title.lowercased())
                    .font(.washiSerif(11))
                    .foregroundColor(Washi.inkFaint)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 4)
    }
}
