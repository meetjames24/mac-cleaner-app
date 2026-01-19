import Foundation

protocol Scanner: AnyObject {
    var category: CleanerCategory { get }
    func scan() async throws -> [CleanableItem]
    func delete(items: [CleanableItem]) async throws
}

extension Scanner {
    func delete(items: [CleanableItem]) async throws {
        let helper = HelperConnection.shared.connect()
        
        for item in items {
            do {
                try FileManager.default.removeItem(at: item.path)
            } catch {
                print("Scanner: Standard delete failed for \(item.name), trying helper...")
                if let helper = helper {
                    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                        helper.deleteFile(at: item.path.path) { success, error in
                            if success {
                                continuation.resume()
                            } else {
                                continuation.resume(throwing: NSError(domain: "Scanner", code: 1, userInfo: [NSLocalizedDescriptionKey: error ?? "Helper failed"]))
                            }
                        }
                    }
                } else {
                    throw error
                }
            }
        }
    }
    
    func getDirectorySize(_ url: URL) -> Int64 {
        print("Checking directory size: \(url.path)")
        
        let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .totalFileAllocatedSizeKey, .isDirectoryKey, .ubiquitousItemDownloadingStatusKey],
            options: [.skipsHiddenFiles]
        )
        
        guard let enumerator = enumerator else {
            print("Access denied to: \(url.path)")
            return 0
        }
        
        var total: Int64 = 0
        var count = 0
        
        while let fileURL = enumerator.nextObject() as? URL {
            autoreleasepool {
                let resourceValues = try? fileURL.resourceValues(forKeys: [.totalFileAllocatedSizeKey, .isDirectoryKey, .ubiquitousItemDownloadingStatusKey])
                
                if let isDir = resourceValues?.isDirectory, isDir {
                    return
                }
                
                // If it's an evicted iCloud file, it's taking up practically 0 bytes on disk
                if let status = resourceValues?.ubiquitousItemDownloadingStatus, status == .notDownloaded {
                    return
                }
                
                total += Int64(resourceValues?.totalFileAllocatedSize ?? 0)
                count += 1
            }
            
            if count % 1000 == 0 {
                print("... still scanning \(url.lastPathComponent): \(count) files found...")
            }
        }
        
        print("Finished scanning \(url.lastPathComponent): \(total) bytes in \(count) files")
        return total
    }
    
    func getFileOnDiskInfo(_ url: URL) -> (size: Int64, isCloudOnly: Bool) {
        let keys: Set<URLResourceKey> = [.totalFileAllocatedSizeKey, .fileSizeKey, .ubiquitousItemDownloadingStatusKey]
        guard let resourceValues = try? url.resourceValues(forKeys: keys) else {
            return (0, false)
        }
        
        let isCloudOnly = resourceValues.ubiquitousItemDownloadingStatus == .notDownloaded
        
        // If it's cloud-only, the actual disk usage is just the metadata/placeholder size
        // which is usually very small (4KB). totalFileAllocatedSize reflects this.
        let diskSize = Int64(resourceValues.totalFileAllocatedSize ?? 0)
        
        return (diskSize, isCloudOnly)
    }
}
