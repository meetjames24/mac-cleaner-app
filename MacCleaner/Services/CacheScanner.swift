import Foundation

class CacheScanner: Scanner {
    let category: CleanerCategory = .cache
    
    // Safety whitelist of folders that should not be touched
    private let whitelist: Set<String> = [
        "com.apple.Spotlight",      // Prevents search re-indexing
        "com.apple.AddressBook",    // Prevents contact sync issues
        "com.apple.HomeKit",        // Prevents smart home glitches
        "com.apple.desktop",        // Prevents wallpaper/icon glitches
        "com.apple.dock",           // Prevents dock resets
        "com.apple.CloudDocs"       // Prevents iCloud sync issues
    ]
    
    func scan() async throws -> [CleanableItem] {
        print("CacheScanner: Starting fast scan...")
        var items: [CleanableItem] = []
        let cachePaths = [
            FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first,
            URL(fileURLWithPath: "/Library/Caches")
        ].compactMap { $0 }
        
        let now = Date()
        let twentyFourHoursAgo = Calendar.current.date(byAdding: .hour, value: -24, to: now) ?? now
        
        for path in cachePaths {
            print("CacheScanner: Enumerating \(path.path)")
            let enumerator = FileManager.default.enumerator(
                at: path,
                includingPropertiesForKeys: [.isDirectoryKey, .contentModificationDateKey, .totalFileAllocatedSizeKey],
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
                    let folderName = fileURL.lastPathComponent
                    
                    // 1. Check Whitelist
                    if whitelist.contains(folderName) {
                        return
                    }
                    
                    let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey, .contentModificationDateKey, .totalFileAllocatedSizeKey])
                    
                    // 2. Check Age (24-hour safety rule)
                    if let modDate = resourceValues?.contentModificationDate, modDate > twentyFourHoursAgo {
                        return
                    }
                    
                    let isDirectory = resourceValues?.isDirectory ?? false
                    let size: Int64
                    
                    if isDirectory {
                        size = getDirectorySizeVeryFast(fileURL)
                    } else {
                        size = Int64(resourceValues?.totalFileAllocatedSize ?? 0)
                    }
                    
                    if size > 0 {
                        items.append(CleanableItem(
                            name: folderName,
                            path: fileURL,
                            size: size,
                            category: .cache,
                            isCloudOnly: false
                        ))
                    }
                }
            }
        }
        print("CacheScanner: Finished scan, found \(items.count) items")
        return items
    }
}
