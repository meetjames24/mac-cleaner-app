import Foundation

struct CleaningRecord: Codable, Identifiable {
    let id: UUID
    let date: Date
    let totalCleaned: Int64
    let categorySizes: [String: Int64]

    init(id: UUID = UUID(), date: Date = Date(), totalCleaned: Int64, categorySizes: [CleanerCategory: Int64]) {
        self.id = id
        self.date = date
        self.totalCleaned = totalCleaned
        self.categorySizes = Dictionary(uniqueKeysWithValues: categorySizes.map { ($0.key.rawValue, $0.value) })
    }
}
