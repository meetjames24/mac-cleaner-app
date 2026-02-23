import Foundation

class LargeFileScanner: Scanner {
    let category: CleanerCategory = .largeFiles
    let sizeThreshold: Int64 = 100 * 1024 * 1024 // 100 MB
    let maxFilesToScan = 10000 // Limit to prevent hanging on huge directories
    
    func scan() async throws -> [CleanableItem] {
        var items: [CleanableItem] = []
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        
        // Only scanning common directories to keep it fast
        let searchPaths = [
            homeDir.appendingPathComponent("Documents"),
            homeDir.appendingPathComponent("Desktop"),
            homeDir.appendingPathComponent("Downloads")
        ]
        
        var totalFileCount = 0
        
        for path in searchPaths {
            // Stop if we've scanned enough files
            if totalFileCount >= maxFilesToScan { break }
            
            let enumerator = FileManager.default.enumerator(
                at: path,
                includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
            
            while let fileURL = enumerator?.nextObject() as? URL {
                totalFileCount += 1
                
                // Yield every 50 files to prevent blocking
                if totalFileCount % 50 == 0 {
                    await Task.yield()
                }
                
                // Stop if we've hit the limit
                if totalFileCount >= maxFilesToScan { break }
                
                autoreleasepool {
                    let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey])
                    if let isDir = resourceValues?.isDirectory, isDir {
                        return
                    }
                    
                    let info = getFileOnDiskInfo(fileURL)
                    if info.size >= sizeThreshold {
                        items.append(CleanableItem(
                            name: fileURL.lastPathComponent,
                            path: fileURL,
                            size: info.size,
                            category: .largeFiles,
                            isCloudOnly: info.isCloudOnly
                        ))
                    }
                }
            }
        }
        
        return items.sorted { $0.size > $1.size }
    }
}
