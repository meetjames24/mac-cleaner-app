import Foundation
import CryptoKit

class DuplicateScanner: Scanner {
    let category: CleanerCategory = .duplicates
    
    // Limit concurrent file reads to prevent disk I/O thrashing
    private let maxConcurrentReads = 4
    
    func scan() async throws -> [CleanableItem] {
        print("DuplicateScanner: Starting scan...")
        var items: [CleanableItem] = []
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        let searchPaths = [
            homeDir.appendingPathComponent("Documents"),
            homeDir.appendingPathComponent("Desktop")
        ]
        
        var filesBySize: [Int64: [URL]] = [:]
        
        for path in searchPaths {
            print("DuplicateScanner: Finding files in \(path.path)")
            let enumerator = FileManager.default.enumerator(
                at: path,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
            
            while let fileURL = enumerator?.nextObject() as? URL {
                autoreleasepool {
                    let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey])
                    if let isDir = resourceValues?.isDirectory, isDir {
                        return
                    }
                    
                    let info = getFileOnDiskInfo(fileURL)
                    // Skip cloud-only files to avoid triggering downloads and because we can't hash them
                    if info.isCloudOnly {
                        return
                    }
                    
                    if info.size > 0 {
                        filesBySize[info.size, default: []].append(fileURL)
                    }
                }
            }
        }
        
        // Only check files with same size (potential duplicates)
        let potentialDuplicateSizes = filesBySize.filter { $0.value.count > 1 }
        print("DuplicateScanner: Found \(potentialDuplicateSizes.count) size groups with potential duplicates")
        
        // Process each size group with tiered hashing
        for (size, urls) in potentialDuplicateSizes {
            let duplicatesInGroup = await findDuplicatesInGroup(urls: urls, fileSize: size)
            items.append(contentsOf: duplicatesInGroup)
        }
        
        print("DuplicateScanner: Finished scan, found \(items.count) duplicates")
        return items
    }
    
    /// Tiered hashing: first 4KB -> first 1MB -> full file (only if needed)
    private func findDuplicatesInGroup(urls: [URL], fileSize: Int64) async -> [CleanableItem] {
        var items: [CleanableItem] = []
        
        // Tier 1: Hash first 4KB
        var tier1Hashes: [String: [URL]] = [:]
        for url in urls {
            if let hash = calculateHash(for: url, byteCount: 4 * 1024) {
                tier1Hashes[hash, default: []].append(url)
            }
        }
        
        // Filter to only groups that still have potential duplicates
        let tier1Matches = tier1Hashes.filter { $0.value.count > 1 }
        
        for (_, matchingURLs) in tier1Matches {
            // Tier 2: Hash first 1MB for files that matched tier 1
            var tier2Hashes: [String: [URL]] = [:]
            
            // Use limited concurrency to avoid disk thrashing
            await withTaskGroup(of: (String, URL)?.self) { group in
                var pending = matchingURLs[...]
                var activeCount = 0
                
                while !pending.isEmpty || activeCount > 0 {
                    // Add tasks up to concurrency limit
                    while activeCount < maxConcurrentReads && !pending.isEmpty {
                        let url = pending.removeFirst()
                        activeCount += 1
                        group.addTask {
                            if let hash = self.calculateHash(for: url, byteCount: 1024 * 1024) {
                                return (hash, url)
                            }
                            return nil
                        }
                    }
                    
                    // Wait for one to complete
                    if let result = await group.next() {
                        activeCount -= 1
                        if let (hash, url) = result {
                            tier2Hashes[hash, default: []].append(url)
                        }
                    }
                }
            }
            
            // For files that match tier 2, they are duplicates
            for (_, duplicates) in tier2Hashes where duplicates.count > 1 {
                // Keep the first one, mark others as duplicates
                for i in 1..<duplicates.count {
                    let url = duplicates[i]
                    items.append(CleanableItem(
                        name: url.lastPathComponent,
                        path: url,
                        size: fileSize,
                        category: .duplicates,
                        isCloudOnly: false
                    ))
                }
            }
        }
        
        return items
    }
    
    private func calculateHash(for url: URL, byteCount: Int) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }
        
        guard let data = try? handle.read(upToCount: byteCount), !data.isEmpty else { return nil }
        
        let hash = SHA256.hash(data: data)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
