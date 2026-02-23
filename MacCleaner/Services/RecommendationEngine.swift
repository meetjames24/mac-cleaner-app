import Foundation

struct RecommendationEngine {
    static func generate(from scanResults: [CleanerCategory: ScanResult]) -> [Recommendation] {
        var recommendations: [Recommendation] = []

        for (category, result) in scanResults {
            guard result.totalSize > 0 else { continue }

            let message: String
            let actionLabel: String

            switch category {
            case .downloads:
                message = "\(FileSizeFormatter.format(result.totalSize)) of old downloads (30+ days)"
                actionLabel = "Review"
            case .trash:
                message = "Your trash has \(FileSizeFormatter.format(result.totalSize))"
                actionLabel = "Empty"
            case .cache:
                message = "\(FileSizeFormatter.format(result.totalSize)) of expired caches"
                actionLabel = "Clear"
            case .largeFiles:
                message = "\(result.items.count) large files using \(FileSizeFormatter.format(result.totalSize))"
                actionLabel = "Review"
            case .unusedApps:
                let appCount = result.items.count
                message = "\(appCount) unused app\(appCount == 1 ? "" : "s") taking \(FileSizeFormatter.format(result.totalSize))"
                actionLabel = "Check"
            case .duplicates:
                message = "\(result.items.count) duplicate files found (\(FileSizeFormatter.format(result.totalSize)))"
                actionLabel = "Review"
            case .mail:
                message = "\(FileSizeFormatter.format(result.totalSize)) of mail attachments"
                actionLabel = "Review"
            case .browser:
                message = "\(FileSizeFormatter.format(result.totalSize)) of browser caches"
                actionLabel = "Clear"
            }

            recommendations.append(Recommendation(
                category: category,
                message: message,
                actionLabel: actionLabel,
                impactSize: result.totalSize
            ))
        }

        return recommendations
            .sorted { $0.impactSize > $1.impactSize }
            .prefix(3)
            .map { $0 }
    }
}
