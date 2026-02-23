import Foundation

class LargeFileScanner: Scanner {
    let category: CleanerCategory = .largeFiles
    let sizeThreshold: Int64 = 100 * 1024 * 1024 // 100 MB
    
    func scan() async throws -> [CleanableItem] {
        var items: [CleanableItem] = []
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        
        // Only scanning common directories to keep it fast
        let searchPaths = [
            homeDir.appendingPathComponent("Documents"),
            homeDir.appendingPathComponent("Desktop"),
            homeDir.appendingPathComponent("Downloads")
        ]
        
        for path in searchPaths {
            let enumerator = FileManager.default.enumerator(
                at: path,
                includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
            
            while let fileURL = enumerator?.nextObject() as? URL {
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
