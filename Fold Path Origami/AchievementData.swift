import Foundation

/// Everything an achievement condition may inspect.
struct ProgressSnapshot {
    let distinctModelsFolded: Int
    let totalFolds: Int
    let stepsViewed: Int
    let streak: Int
    let favoritesCount: Int
    let codexRead: Int
    let maxFoldsOfOneModel: Int
    let completedPerTier: [FoldTier: Int]
    let completedIds: Set<String>

    func tierDone(_ tier: FoldTier) -> Bool {
        completedPerTier[tier, default: 0] >= ModelLibrary.models(in: tier).count
    }
}

struct Achievement: Identifiable {
    let id: String
    let name: String
    let detail: String
    let check: (ProgressSnapshot) -> Bool
}

let achievementCatalog: [Achievement] = [
    Achievement(id: "first_fold", name: "First Crease",
                detail: "Complete your first model.",
                check: { $0.distinctModelsFolded >= 1 }),
    Achievement(id: "three_models", name: "Warming Up",
                detail: "Complete 3 different models.",
                check: { $0.distinctModelsFolded >= 3 }),
    Achievement(id: "six_models", name: "Steady Hands",
                detail: "Complete 6 different models.",
                check: { $0.distinctModelsFolded >= 6 }),
    Achievement(id: "ten_models", name: "Paper Artisan",
                detail: "Complete 10 different models.",
                check: { $0.distinctModelsFolded >= 10 }),
    Achievement(id: "all_models", name: "Master of the Square",
                detail: "Complete every model in the library.",
                check: { $0.distinctModelsFolded >= ModelLibrary.all.count }),
    Achievement(id: "beginner_done", name: "First Steps",
                detail: "Complete every Beginner model.",
                check: { $0.tierDone(.beginner) }),
    Achievement(id: "intermediate_done", name: "Finding the Rhythm",
                detail: "Complete every Intermediate model.",
                check: { $0.tierDone(.intermediate) }),
    Achievement(id: "advanced_done", name: "Sharp Creases",
                detail: "Complete every Advanced model.",
                check: { $0.tierDone(.advanced) }),
    Achievement(id: "expert_done", name: "Grand Folder",
                detail: "Complete every Expert model.",
                check: { $0.tierDone(.expert) }),
    Achievement(id: "crane_folded", name: "A Thousand Begins",
                detail: "Fold the Classic Crane.",
                check: { $0.completedIds.contains("crane") }),
    Achievement(id: "repeat_three", name: "Muscle Memory",
                detail: "Fold the same model 3 times.",
                check: { $0.maxFoldsOfOneModel >= 3 }),
    Achievement(id: "repeat_five", name: "By Heart",
                detail: "Fold the same model 5 times.",
                check: { $0.maxFoldsOfOneModel >= 5 }),
    Achievement(id: "folds_ten", name: "Production Line",
                detail: "Complete 10 folds in total, repeats included.",
                check: { $0.totalFolds >= 10 }),
    Achievement(id: "folds_twentyfive", name: "Paper Mill",
                detail: "Complete 25 folds in total, repeats included.",
                check: { $0.totalFolds >= 25 }),
    Achievement(id: "steps_100", name: "Diagram Reader",
                detail: "View 100 diagram steps.",
                check: { $0.stepsViewed >= 100 }),
    Achievement(id: "steps_500", name: "Diagram Devourer",
                detail: "View 500 diagram steps.",
                check: { $0.stepsViewed >= 500 }),
    Achievement(id: "streak_3", name: "Three-Day Ritual",
                detail: "Fold on 3 days in a row.",
                check: { $0.streak >= 3 }),
    Achievement(id: "streak_7", name: "Week of Paper",
                detail: "Fold on 7 days in a row.",
                check: { $0.streak >= 7 }),
    Achievement(id: "favorites_3", name: "Curator",
                detail: "Mark 3 models as favorites.",
                check: { $0.favoritesCount >= 3 }),
    Achievement(id: "codex_all", name: "Scholar of Folds",
                detail: "Read every entry in the Folds Codex.",
                check: { $0.codexRead >= codexEntries.count })
]
