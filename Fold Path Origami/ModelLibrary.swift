import Foundation

/// Central registry of every authored model, ordered by tier.
enum ModelLibrary {
    static let all: [OrigamiModel] =
        beginnerModels + intermediateModels + advancedModels + expertModels

    static func models(in tier: FoldTier) -> [OrigamiModel] {
        all.filter { $0.tier == tier }
    }

    static func model(id: String) -> OrigamiModel? {
        all.first { $0.id == id }
    }

    static var totalSteps: Int {
        all.reduce(0) { $0 + $1.steps.count }
    }
}
