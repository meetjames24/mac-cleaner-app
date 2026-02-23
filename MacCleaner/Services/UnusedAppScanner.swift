import Foundation

class UnusedAppScanner: Scanner {
    let category: CleanerCategory = .unusedApps
    
    func scan() async throws -> [CleanableItem] {
        var items: [CleanableItem] = []
        let appsURL = URL(fileURLWithPath: "/Applications")
        
        let enumerator = FileManager.default.enumerator(
            at: appsURL,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey],
            options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
        )
        
        let now = Date()
        let calendar = Calendar.current
        
        var appCount = 0
        while let fileURL = enumerator?.nextObject() as? URL {
            appCount += 1
            // Yield every 10 apps (app sizing is expensive)
            if appCount % 10 == 0 {
                await Task.yield()
            }
            
            if fileURL.pathExtension == "app" {
                let resourceValues = try fileURL.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
                if let modDate = resourceValues.contentModificationDate {
                    let components = calendar.dateComponents([.month], from: modDate, to: now)
                    if let months = components.month, months >= 3 { // Unused for 3 months
                        let (size, _) = getDirectorySizeFast(fileURL, maxFiles: 5000, timeoutSeconds: 1.0)
                        items.append(CleanableItem(
                            name: fileURL.lastPathComponent,
                            path: fileURL,
                            size: size,
                            category: .unusedApps,
                            isCloudOnly: false
                        ))
                    }
                }
            }
        }
        
        return items
    }
}
