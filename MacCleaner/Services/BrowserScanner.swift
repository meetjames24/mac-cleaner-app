import Foundation

class BrowserScanner: Scanner {
    let category: CleanerCategory = .browser
    
    func scan() async throws -> [CleanableItem] {
        var items: [CleanableItem] = []
        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        
        let browserCachePaths: [String: String] = [
            "Safari": "Library/Caches/com.apple.Safari",
            "Chrome": "Library/Caches/Google/Chrome",
            "Firefox": "Library/Caches/Firefox/Profiles"
        ]
        
        for (browser, relativePath) in browserCachePaths {
            let path = homeDir.appendingPathComponent(relativePath)
            if FileManager.default.fileExists(atPath: path.path) {
                let size = getDirectorySizeVeryFast(path)
                items.append(CleanableItem(
                    name: "\(browser) Cache",
                    path: path,
                    size: size,
                    category: .browser,
                    isCloudOnly: false
                ))
            }
        }
        
        return items
    }
}
