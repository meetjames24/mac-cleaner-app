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
    
    /// Fast directory size with file count limit and timeout to prevent hangs
    /// Returns (size, isEstimate) - isEstimate is true if we hit limits
    func getDirectorySizeFast(_ url: URL, maxFiles: Int = 5000, timeoutSeconds: Double = 2.0) -> (size: Int64, isEstimate: Bool) {
        let startTime = Date()
        
        let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.totalFileAllocatedSizeKey, .isDirectoryKey, .ubiquitousItemDownloadingStatusKey],
            options: [.skipsHiddenFiles]
        )
        
        guard let enumerator = enumerator else {
            return (0, false)
        }
        
        var total: Int64 = 0
        var count = 0
        var hitLimit = false
        
        while let fileURL = enumerator.nextObject() as? URL {
            // Check timeout every 100 files
            if count % 100 == 0 && Date().timeIntervalSince(startTime) > timeoutSeconds {
                hitLimit = true
                break
            }
            
            // Check file count limit
            if count >= maxFiles {
                hitLimit = true
                break
            }
            
            autoreleasepool {
                let resourceValues = try? fileURL.resourceValues(forKeys: [.totalFileAllocatedSizeKey, .isDirectoryKey, .ubiquitousItemDownloadingStatusKey])
                
                if let isDir = resourceValues?.isDirectory, isDir {
                    return
                }
                
                if let status = resourceValues?.ubiquitousItemDownloadingStatus, status == .notDownloaded {
                    return
                }
                
                total += Int64(resourceValues?.totalFileAllocatedSize ?? 0)
                count += 1
            }
        }
        
        // If we hit limits, extrapolate (rough estimate)
        if hitLimit && count > 0 {
            // We can't know total files, but we sampled `count` files
            // Just return what we have - it's better than hanging
            print("getDirectorySizeFast: Hit limit for \(url.lastPathComponent) after \(count) files, size so far: \(total)")
        }
        
        return (total, hitLimit)
    }
    
    /// Extremely fast directory size for initial scans to prevent hangs
    func getDirectorySizeVeryFast(_ url: URL) -> Int64 {
        // Only sample the first 100 items or 100ms
        let (size, _) = getDirectorySizeFast(url, maxFiles: 100, timeoutSeconds: 0.1)
        return size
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
