import SwiftUI

struct MoreView: View {
    @EnvironmentObject var store: FoldStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("More")
                        .font(.washiTitle(30))
                        .foregroundColor(Washi.ink)
                    Text("Progress, milestones and preferences.")
                        .font(.washiSerif(14))
                        .foregroundColor(Washi.inkFaint)
                }

                NavigationLink(destination: AchievementsView()) {
                    moreRow(icon: AnyView(CraftIcon(shape: MedalShape(), size: 24,
                                                    color: Washi.terracotta, lineWidth: 1.8)),
                            title: "Achievements",
                            subtitle: "\(store.save.achievements.count) of \(achievementCatalog.count) earned")
                }
                .buttonStyle(PlainButtonStyle())

                NavigationLink(destination: StatsView()) {
                    moreRow(icon: AnyView(CraftIcon(shape: StatBarsShape(), size: 24,
                                                    color: Washi.indigo, filled: true)),
                            title: "Statistics",
                            subtitle: "Folds, steps and streaks")
                }
                .buttonStyle(PlainButtonStyle())

                NavigationLink(destination: SettingsView()) {
                    moreRow(icon: AnyView(CraftIcon(shape: GearShape(), size: 24,
                                                    color: Washi.moss, lineWidth: 1.6)),
                            title: "Settings",
                            subtitle: "Sound, haptics, mirror mode")
                }
                .buttonStyle(PlainButtonStyle())

                aboutCard

                Spacer(minLength: 24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .background(PaperBackground())
        .navigationBarHidden(true)
    }

    private func moreRow(icon: AnyView, title: String, subtitle: String) -> some View {
        WashiCard(padding: 14) {
            HStack(spacing: 14) {
                icon
                    .frame(width: 34)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.washiTitle(16))
                        .foregroundColor(Washi.ink)
                    Text(subtitle)
                        .font(.washiSerif(12))
                        .foregroundColor(Washi.inkFaint)
                }
                Spacer(minLength: 0)
                CraftIcon(shape: ChevronShape(pointingLeft: false), size: 14,
                          color: Washi.inkFaint.opacity(0.6), lineWidth: 2)
            }
        }
    }

    private var aboutCard: some View {
        WashiCard {
            VStack(spacing: 10) {
                CraneSilhouetteShape()
                    .fill(Washi.indigo)
                    .frame(width: 64, height: 64)
                Text("Fold Path Origami")
                    .font(.washiTitle(17))
                    .foregroundColor(Washi.ink)
                Text("A step-by-step folding companion. \(ModelLibrary.all.count) models, \(ModelLibrary.totalSteps) hand-drawn diagram steps and a codex of classic techniques - all offline, at your own pace.")
                    .font(.washiSerif(13))
                    .foregroundColor(Washi.inkFaint)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Version 1.0")
                    .font(.washiSerif(11))
                    .foregroundColor(Washi.inkFaint.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Achievements

struct AchievementsView: View {
    @EnvironmentObject var store: FoldStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(store.save.achievements.count) of \(achievementCatalog.count) earned")
                    .font(.washiSerif(14))
                    .foregroundColor(Washi.inkFaint)
                    .padding(.top, 4)

                ForEach(achievementCatalog) { achievement in
                    achievementRow(achievement)
                }
                Spacer(minLength: 30)
            }
            .padding(.horizontal, 16)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(Text("Achievements"))
    }

    private func achievementRow(_ achievement: Achievement) -> some View {
        let earned = store.save.achievements.contains(achievement.id)
        return WashiCard(padding: 12) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(earned ? Washi.terracotta.opacity(0.16) : Washi.grain.opacity(0.2))
                        .frame(width: 46, height: 46)
                    CraftIcon(shape: MedalShape(), size: 26,
                              color: earned ? Washi.terracotta : Washi.inkFaint.opacity(0.45),
                              lineWidth: 1.8)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(achievement.name)
                        .font(.washiTitle(15))
                        .foregroundColor(earned ? Washi.ink : Washi.inkFaint)
                    Text(achievement.detail)
                        .font(.washiSerif(12))
                        .foregroundColor(Washi.inkFaint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                if earned {
                    CraftIcon(shape: CheckShape(), size: 15, color: Washi.moss, lineWidth: 2.4)
                }
            }
            .opacity(earned ? 1 : 0.8)
        }
    }
}

// MARK: - Statistics

struct StatsView: View {
    @EnvironmentObject var store: FoldStore

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                statTiles
                    .padding(.top, 4)

                SectionHeading(text: "Tier Progress")
                ForEach(FoldTier.allCases, id: \.rawValue) { tier in
                    tierBar(tier)
                }

                Spacer(minLength: 30)
            }
            .padding(.horizontal, 16)
        }
        .background(PaperBackground())
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(Text("Statistics"))
    }

    private var statTiles: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                statTile(value: "\(store.distinctModelsFolded)", label: "Models folded", color: Washi.terracotta)
                statTile(value: "\(store.totalFolds)", label: "Total folds", color: Washi.indigo)
            }
            HStack(spacing: 10) {
                statTile(value: "\(store.save.stepsViewed)", label: "Steps viewed", color: Washi.moss)
                statTile(value: "\(store.save.streak)", label: "Day streak", color: Washi.terracotta)
            }
            HStack(spacing: 10) {
                statTile(value: "\(store.save.codexRead.count)/\(codexEntries.count)", label: "Codex studied", color: Washi.indigo)
                statTile(value: "\(store.save.achievements.count)/\(achievementCatalog.count)", label: "Achievements", color: Washi.moss)
            }
        }
    }

    private func statTile(value: String, label: String, color: Color) -> some View {
        WashiCard(padding: 14) {
            VStack(spacing: 4) {
                Text(value)
                    .font(.washiTitle(24))
                    .foregroundColor(color)
                Text(label)
                    .font(.washiSerif(12))
                    .foregroundColor(Washi.inkFaint)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func tierBar(_ tier: FoldTier) -> some View {
        let total = ModelLibrary.models(in: tier).count
        let done = store.completedCount(in: tier)
        let fraction = total > 0 ? CGFloat(done) / CGFloat(total) : 0

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(tier.title)
                    .font(.washiTitle(14))
                    .foregroundColor(Washi.ink)
                Spacer()
                Text("\(done)/\(total)")
                    .font(.washiSerif(12))
                    .foregroundColor(Washi.inkFaint)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Washi.grain.opacity(0.3))
                    Capsule()
                        .fill(Washi.tierColor(tier))
                        .frame(width: max(geo.size.width * fraction, fraction > 0 ? 10 : 0))
                }
            }
            .frame(height: 10)
        }
        .padding(.vertical, 2)
    }
}
