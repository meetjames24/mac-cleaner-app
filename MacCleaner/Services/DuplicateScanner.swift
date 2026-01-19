import Foundation
import CryptoKit

class DuplicateScanner: Scanner {
    let category: CleanerCategory = .duplicates
    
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
                includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
                options: [.skipsHiddenFiles]
            )
            
            while let fileURL = enumerator?.nextObject() as? URL {
                let resourceValues = try? fileURL.resourceValues(forKeys: [.isDirectoryKey])
                if let isDir = resourceValues?.isDirectory, isDir {
                    continue
                }
                
                let info = getFileOnDiskInfo(fileURL)
                // Skip cloud-only files to avoid triggering downloads and because we can't hash them
                if info.isCloudOnly {
                    continue
                }
                
                if info.size > 0 {
                    filesBySize[info.size, default: []].append(fileURL)
                }
            }
        }
        
        // Only check files with same size
        let potentialDuplicateSizes = filesBySize.filter { $0.value.count > 1 }
        print("DuplicateScanner: Found \(potentialDuplicateSizes.count) size groups with potential duplicates")
        
        for (size, urls) in potentialDuplicateSizes {
            var hashes: [String: [URL]] = [:]
            
            for url in urls {
                if let hash = try? calculatePartialHash(for: url) {
                    hashes[hash, default: []].append(url)
                }
            }
            
            for (_, duplicates) in hashes where duplicates.count > 1 {
                // Keep the first one, mark others as duplicates
                for i in 1..<duplicates.count {
                    let url = duplicates[i]
                    items.append(CleanableItem(
                        name: url.lastPathComponent,
                        path: url,
                        size: size,
                        category: .duplicates,
                        isCloudOnly: false
                    ))
                }
            }
        }
        
        print("DuplicateScanner: Finished scan, found \(items.count) duplicates")
        return items
    }
    
    private func calculatePartialHash(for url: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        
        // Read first 1MB for hashing
        if let data = try handle.read(upToCount: 1024 * 1024) {
            let hash = SHA256.hash(data: data)
            return hash.compactMap { String(format: "%02x", $0) }.joined()
        }
        return ""
    }
}
