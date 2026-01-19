import Foundation

struct CleanableItem: Identifiable, Hashable {
    let id: UUID
    let name: String
    let path: URL
    let size: Int64
    let category: CleanerCategory
    var isSelected: Bool = true
    let isCloudOnly: Bool
    
    init(id: UUID = UUID(), name: String, path: URL, size: Int64, category: CleanerCategory, isCloudOnly: Bool = false) {
        self.id = id
        self.name = name
        self.path = path
        self.size = size
        self.category = category
        self.isCloudOnly = isCloudOnly
    }
}

enum CleanerCategory: String, CaseIterable, Identifiable {
    case cache = "Caches"
    case downloads = "Downloads"
    case trash = "Trash"
    case largeFiles = "Large Files"
    case duplicates = "Duplicates"
    case unusedApps = "Unused Apps"
    case mail = "Mail"
    case browser = "Browser"
    
    var id: String { self.rawValue }
    
    var iconName: String {
        switch self {
        case .cache: return "archivebox"
        case .downloads: return "arrow.down.circle"
        case .trash: return "trash"
        case .largeFiles: return "doc.text"
        case .duplicates: return "doc.on.doc"
        case .unusedApps: return "app.badge"
        case .mail: return "envelope"
        case .browser: return "globe"
        }
    }
}

struct ScanResult {
    let category: CleanerCategory
    var items: [CleanableItem]
    var totalSize: Int64 {
        items.reduce(0) { $0 + $1.size }
    }
}
