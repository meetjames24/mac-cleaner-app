import Foundation

class TrashScanner: Scanner {
    let category: CleanerCategory = .trash
    
    func scan() async throws -> [CleanableItem] {
        var items: [CleanableItem] = []
        guard let trashURL = FileManager.default.urls(for: .trashDirectory, in: .userDomainMask).first else {
            return []
        }
        
        let enumerator = FileManager.default.enumerator(
            at: trashURL,
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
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
                let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey])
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
                        category: .trash,
                        isCloudOnly: isCloudOnly
                    ))
                }
            }
        }
        return items
    }
}
