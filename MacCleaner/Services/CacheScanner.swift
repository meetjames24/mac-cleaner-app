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
        print("CacheScanner: Starting balanced scan...")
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
                includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey, .contentModificationDateKey],
                options: [.skipsHiddenFiles, .skipsSubdirectoryDescendants]
            )
            
            while let fileURL = enumerator?.nextObject() as? URL {
                let folderName = fileURL.lastPathComponent
                
                // 1. Check Whitelist
                if whitelist.contains(folderName) {
                    print("CacheScanner: Skipping critical system folder: \(folderName)")
                    continue
                }
                
                let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey, .contentModificationDateKey])
                
                // 2. Check Age (24-hour safety rule)
                if let modDate = resourceValues?.contentModificationDate, modDate > twentyFourHoursAgo {
                    print("CacheScanner: Skipping active cache: \(folderName) (Modified: \(modDate))")
                    continue
                }
                
                let isDirectory = resourceValues?.isDirectory ?? false
                let size: Int64
                let isCloudOnly: Bool
                
                if isDirectory {
                    size = getDirectorySize(fileURL)
                    isCloudOnly = false
                } else {
                    let info = getFileOnDiskInfo(fileURL)
                    size = info.size
                    isCloudOnly = info.isCloudOnly
                }
                
                if size > 0 || isCloudOnly {
                    items.append(CleanableItem(
                        name: folderName,
                        path: fileURL,
                        size: size,
                        category: .cache,
                        isCloudOnly: isCloudOnly
                    ))
                }
            }
        }
        print("CacheScanner: Finished scan, found \(items.count) safe items")
        return items
    }
}
