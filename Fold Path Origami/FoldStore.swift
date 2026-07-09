import SwiftUI
import AudioToolbox

// MARK: - Persistent save data (fpo.* namespace)
// Every field decodes with decodeIfPresent ?? default so adding fields later
// can never wipe an existing save.

struct FoldSaveData: Codable {
    var completions: [String: Int] = [:]      // model id -> times folded
    var favorites: Set<String> = []
    var stepsViewed: Int = 0
    var streak: Int = 0
    var lastFoldDay: String = ""
    var achievements: Set<String> = []
    var codexRead: Set<String> = []
    var onboardingDone: Bool = false
    var soundOn: Bool = true
    var hapticsOn: Bool = true
    var mirrorMode: Bool = false

    init() {}

    enum CodingKeys: String, CodingKey {
        case completions, favorites, stepsViewed, streak, lastFoldDay
        case achievements, codexRead, onboardingDone, soundOn, hapticsOn, mirrorMode
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        completions = (try? c.decodeIfPresent([String: Int].self, forKey: .completions)) ?? nil ?? [:]
        favorites = (try? c.decodeIfPresent(Set<String>.self, forKey: .favorites)) ?? nil ?? []
        stepsViewed = (try? c.decodeIfPresent(Int.self, forKey: .stepsViewed)) ?? nil ?? 0
        streak = (try? c.decodeIfPresent(Int.self, forKey: .streak)) ?? nil ?? 0
        lastFoldDay = (try? c.decodeIfPresent(String.self, forKey: .lastFoldDay)) ?? nil ?? ""
        achievements = (try? c.decodeIfPresent(Set<String>.self, forKey: .achievements)) ?? nil ?? []
        codexRead = (try? c.decodeIfPresent(Set<String>.self, forKey: .codexRead)) ?? nil ?? []
        onboardingDone = (try? c.decodeIfPresent(Bool.self, forKey: .onboardingDone)) ?? nil ?? false
        soundOn = (try? c.decodeIfPresent(Bool.self, forKey: .soundOn)) ?? nil ?? true
        hapticsOn = (try? c.decodeIfPresent(Bool.self, forKey: .hapticsOn)) ?? nil ?? true
        mirrorMode = (try? c.decodeIfPresent(Bool.self, forKey: .mirrorMode)) ?? nil ?? false
    }
}

// MARK: - Store

final class FoldStore: ObservableObject {
    static let saveKey = "fpo.save.v1"

    @Published var save: FoldSaveData {
        didSet { persist() }
    }
    @Published var toastText: String?

    private var toastDismissWork: DispatchWorkItem?

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.saveKey),
           let decoded = try? JSONDecoder().decode(FoldSaveData.self, from: data) {
            save = decoded
        } else {
            save = FoldSaveData()
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(save) {
            UserDefaults.standard.set(data, forKey: Self.saveKey)
        }
    }

    // MARK: Derived progress

    var distinctModelsFolded: Int {
        save.completions.filter { $0.value > 0 }.count
    }

    var totalFolds: Int {
        save.completions.values.reduce(0, +)
    }

    func timesFolded(_ modelId: String) -> Int {
        save.completions[modelId] ?? 0
    }

    func isCompleted(_ modelId: String) -> Bool {
        timesFolded(modelId) > 0
    }

    func completedCount(in tier: FoldTier) -> Int {
        ModelLibrary.models(in: tier).filter { isCompleted($0.id) }.count
    }

    /// Beginner is always open; each later tier opens after finishing
    /// `unlockRequirement` models of the tier before it.
    static let unlockRequirement = 2

    func isUnlocked(_ tier: FoldTier) -> Bool {
        guard let prev = tier.previous else { return true }
        return completedCount(in: prev) >= Self.unlockRequirement
    }

    func snapshot() -> ProgressSnapshot {
        var perTier: [FoldTier: Int] = [:]
        for tier in FoldTier.allCases {
            perTier[tier] = completedCount(in: tier)
        }
        return ProgressSnapshot(
            distinctModelsFolded: distinctModelsFolded,
            totalFolds: totalFolds,
            stepsViewed: save.stepsViewed,
            streak: save.streak,
            favoritesCount: save.favorites.count,
            codexRead: save.codexRead.count,
            maxFoldsOfOneModel: save.completions.values.max() ?? 0,
            completedPerTier: perTier,
            completedIds: Set(save.completions.filter { $0.value > 0 }.keys)
        )
    }

    // MARK: Mutations

    func completeModel(_ modelId: String) {
        save.completions[modelId, default: 0] += 1
        updateStreak()
        checkAchievements()
        successHaptic()
        playSound(1054)
    }

    func viewedStep() {
        save.stepsViewed += 1
    }

    func toggleFavorite(_ modelId: String) {
        if save.favorites.contains(modelId) {
            save.favorites.remove(modelId)
        } else {
            save.favorites.insert(modelId)
        }
        checkAchievements()
        lightHaptic()
    }

    func markCodexRead(_ entryId: String) {
        guard !save.codexRead.contains(entryId) else { return }
        save.codexRead.insert(entryId)
        checkAchievements()
    }

    func finishOnboarding() {
        save.onboardingDone = true
    }

    func resetProgress() {
        let sound = save.soundOn
        let haptics = save.hapticsOn
        let mirror = save.mirrorMode
        var fresh = FoldSaveData()
        fresh.soundOn = sound
        fresh.hapticsOn = haptics
        fresh.mirrorMode = mirror
        fresh.onboardingDone = true
        save = fresh
    }

    // MARK: Streak

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    private func updateStreak() {
        let today = Self.dayFormatter.string(from: Date())
        if save.lastFoldDay == today { return }
        let yesterday = Self.dayFormatter.string(from: Date(timeIntervalSinceNow: -86400))
        if save.lastFoldDay == yesterday {
            save.streak += 1
        } else {
            save.streak = 1
        }
        save.lastFoldDay = today
    }

    // MARK: Achievements

    private func checkAchievements() {
        let snap = snapshot()
        var newlyUnlocked: [Achievement] = []
        for achievement in achievementCatalog where !save.achievements.contains(achievement.id) {
            if achievement.check(snap) {
                save.achievements.insert(achievement.id)
                newlyUnlocked.append(achievement)
            }
        }
        if let last = newlyUnlocked.last {
            showToast("Achievement: \(last.name)")
        }
    }

    private func showToast(_ text: String) {
        toastDismissWork?.cancel()
        withAnimation(.easeOut(duration: 0.25)) {
            toastText = text
        }
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.easeIn(duration: 0.25)) {
                self?.toastText = nil
            }
        }
        toastDismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6, execute: work)
    }

    // MARK: Feedback

    func lightHaptic() {
        guard save.hapticsOn else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func successHaptic() {
        guard save.hapticsOn else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    func playSound(_ id: SystemSoundID = 1104) {
        guard save.soundOn else { return }
        AudioServicesPlaySystemSound(id)
    }
}
