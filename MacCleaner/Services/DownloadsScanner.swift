import Foundation

class DownloadsScanner: Scanner {
    let category: CleanerCategory = .downloads
    let daysThreshold: Int = 30
    
    func scan() async throws -> [CleanableItem] {
        var items: [CleanableItem] = []
        guard let downloadsURL = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first else {
            return []
        }
        
        let now = Date()
        let calendar = Calendar.current
        
        let enumerator = FileManager.default.enumerator(
            at: downloadsURL,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey, .isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
        )
        
        var fileCount = 0
        while let fileURL = enumerator?.nextObject() as? URL {
            fileCount += 1
            // Yield every 50 files to prevent blocking
            if fileCount % 50 == 0 {
                await Task.yield()
            }
            
            autoreleasepool {
                let resourceValues = try? fileURL.resourceValues(forKeys: [.contentModificationDateKey, .isDirectoryKey])
                if let modDate = resourceValues?.contentModificationDate {
                    
                    let components = calendar.dateComponents([.day], from: modDate, to: now)
                    if let days = components.day, days >= daysThreshold {
                        let isDirectory = resourceValues?.isDirectory ?? false
                        let size: Int64
                        let isCloudOnly: Bool
                        
                        if isDirectory {
                            size = getDirectorySizeVeryFast(fileURL)
                            isCloudOnly = false
                        } else {
                            let info = getFileOnDiskInfo(fileURL)
                            size = info.size
                            isCloudOnly = info.isCloudOnly
                        }
                        
                        if size > 0 || isCloudOnly {
                            items.append(CleanableItem(
                                name: fileURL.lastPathComponent,
                                path: fileURL,
                                size: size,
                                category: .downloads,
                                isCloudOnly: isCloudOnly
                            ))
                        }
                    }
                }
            }
        }
        return items
    }
}
