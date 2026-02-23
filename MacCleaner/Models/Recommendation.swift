import Foundation

struct Recommendation: Identifiable {
    let id = UUID()
    let category: CleanerCategory
    let message: String
    let actionLabel: String
    let impactSize: Int64
}
