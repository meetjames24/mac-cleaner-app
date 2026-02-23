import Foundation

class CleaningHistoryService {
    static let shared = CleaningHistoryService()
    private let key = "cleaningHistory"
    private let maxRecords = 30

    private init() {}

    var records: [CleaningRecord] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([CleaningRecord].self, from: data) else {
            return []
        }
        return decoded.sorted { $0.date > $1.date }
    }

    func addRecord(_ record: CleaningRecord) {
        var current = records
        current.insert(record, at: 0)
        if current.count > maxRecords {
            current = Array(current.prefix(maxRecords))
        }
        if let data = try? JSONEncoder().encode(current) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    var recentRecords: [CleaningRecord] {
        Array(records.prefix(7))
    }

    var totalCleanedThisMonth: Int64 {
        let calendar = Calendar.current
        let startOfMonth = calendar.dateInterval(of: .month, for: Date())?.start ?? Date()
        return records
            .filter { $0.date >= startOfMonth }
            .reduce(0) { $0 + $1.totalCleaned }
    }

    var totalCleanedAllTime: Int64 {
        records.reduce(0) { $0 + $1.totalCleaned }
    }
}
