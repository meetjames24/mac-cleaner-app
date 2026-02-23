import Foundation

class MailScanner: Scanner {
    let category: CleanerCategory = .mail
    
    func scan() async throws -> [CleanableItem] {
        print("MailScanner: Starting safe attachment scan...")
        var items: [CleanableItem] = []
        let mailPath = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Mail")
        
        guard FileManager.default.fileExists(atPath: mailPath.path) else {
            print("MailScanner: Mail folder not found at \(mailPath.path)")
            return []
        }
        
        // We only want to look for "Attachments" folders to avoid scanning millions of small email files
        let enumerator = FileManager.default.enumerator(
            at: mailPath,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )
        
        var attachmentsFolders: [URL] = []
        print("MailScanner: Locating attachment directories...")
        
        var searchCount = 0
        while let fileURL = enumerator?.nextObject() as? URL {
            searchCount += 1
            // Yield every 100 files during folder search
            if searchCount % 100 == 0 {
                await Task.yield()
            }
            
            if fileURL.lastPathComponent == "Attachments" {
                attachmentsFolders.append(fileURL)
                enumerator?.skipDescendants() // We found the folder, no need to look inside it yet
            }
        }
        
        print("MailScanner: Found \(attachmentsFolders.count) attachment directories. Scanning contents...")
        
        for folderURL in attachmentsFolders {
            let folderEnumerator = FileManager.default.enumerator(
                at: folderURL,
                includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
            
            var count = 0
            while let fileURL = folderEnumerator?.nextObject() as? URL {
                count += 1
                // Yield every 50 files to prevent blocking
                if count % 50 == 0 {
                    await Task.yield()
                }
                
                autoreleasepool {
                    let resourceValues = try? fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey])
                    if let isDir = resourceValues?.isDirectory, isDir {
                        return
                    }
                    
                    let info = getFileOnDiskInfo(fileURL)
                    if info.size > 0 || info.isCloudOnly {
                        items.append(CleanableItem(
                            name: fileURL.lastPathComponent,
                            path: fileURL,
                            size: info.size,
                            category: .mail,
                            isCloudOnly: info.isCloudOnly
                        ))
                    }
                }
                
                if count % 1000 == 0 && count > 0 {
                    print("... still scanning Mail attachments: \(count) files found in \(folderURL.lastPathComponent)...")
                }
            }
        }
        
        print("MailScanner: Finished scan, found \(items.count) attachments")
        return items
    }
}
