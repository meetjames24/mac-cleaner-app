import Foundation
import SwiftUI
import Combine
class CleanerViewModel: ObservableObject {
    @Published var scanResults: [CleanerCategory: ScanResult] = [:]
    @Published var isScanning = false
    @Published var isCleaning = false
    @Published var isCleaningFinished = false
    @Published var lastCleanedSize: Int64 = 0
    @Published var scanProgress: Double = 0.0
    @Published var currentScanningCategory: CleanerCategory?
    
    // Track selections and sizes in a separate dictionary to avoid filtering large arrays
    @Published var selectedIDs: [CleanerCategory: Set<UUID>] = [:]
    @Published var selectedSizes: [CleanerCategory: Int64] = [:]
    @Published var recommendations: [Recommendation] = []
    @Published var cleaningHistory: [CleaningRecord] = []

    init() {
        cleaningHistory = CleaningHistoryService.shared.recentRecords
    }

    private var scanners: [Scanner] {
        var allScanners: [Scanner] = [
            CacheScanner(),
            DownloadsScanner(),
            TrashScanner(),
            LargeFileScanner(),
            BrowserScanner(),
            UnusedAppScanner(),
            MailScanner()
        ]
        
        if UserDefaults.standard.bool(forKey: "enableDuplicateScanning") {
            allScanners.append(DuplicateScanner())
        }
        
        return allScanners
    }
    
    var totalCleanableSize: Int64 {
        scanResults.values.reduce(0) { $0 + $1.totalSize }
    }
    
    // Efficiently toggle selection for a single item
    func toggleSelection(for item: CleanableItem) {
        var currentSet = selectedIDs[item.category] ?? []
        var currentSize = selectedSizes[item.category] ?? 0
        
        if currentSet.contains(item.id) {
            currentSet.remove(item.id)
            currentSize -= item.size
        } else {
            currentSet.insert(item.id)
            currentSize += item.size
        }
        
        selectedIDs[item.category] = currentSet
        selectedSizes[item.category] = currentSize
    }
    
    // Efficiently toggle all items in a category
    func toggleAll(for category: CleanerCategory) {
        guard let result = scanResults[category] else { return }
        
        let currentSet = selectedIDs[category] ?? []
        
        if currentSet.count == result.items.count {
            // Deselect all
            selectedIDs[category] = []
            selectedSizes[category] = 0
        } else {
            // Select all
            selectedIDs[category] = Set(result.items.map { $0.id })
            selectedSizes[category] = result.totalSize
        }
    }
    
    @MainActor
    func startScan() async {
        isScanning = true
        isCleaningFinished = false
        scanProgress = 0
        scanResults.removeAll()
        selectedIDs.removeAll()
        selectedSizes.removeAll()
        
        let scannersToRun = scanners
        let totalScanners = Double(scannersToRun.count)
        var completedCount = 0.0
        
        // Run all scanners in parallel using Task.detached to avoid blocking the cooperative pool
        await withTaskGroup(of: (CleanerCategory, [CleanableItem], Set<UUID>, Int64)?.self) { group in
            for scanner in scannersToRun {
                // Capture category before entering the task to avoid actor isolation issues
                let scannerCategory = scanner.category
                group.addTask {
                    // Use Task.detached to run I/O work on a separate executor
                    return await Task.detached(priority: .userInitiated) {
                        do {
                            let items = try await scanner.scan()
                            let ids = Set(items.map { $0.id })
                            let totalSize = items.reduce(0) { $0 + $1.size }
                            return (scannerCategory, items, ids, totalSize)
                        } catch {
                            print("Error scanning \(scannerCategory): \(error)")
                            return nil
                        }
                    }.value
                }
            }
            
            // Collect results as they complete
            for await result in group {
                if let (category, items, ids, totalSize) = result {
                    let scanResult = ScanResult(category: category, items: items)
                    
                    completedCount += 1.0
                    let newProgress = completedCount / totalScanners
                    
                    // Update UI on main actor
                    withAnimation(.easeInOut) {
                        self.scanProgress = newProgress
                        self.scanResults[category] = scanResult
                        self.selectedIDs[category] = ids
                        self.selectedSizes[category] = totalSize
                    }
                    
                    print("Completed scan for: \(category.rawValue) - found \(items.count) items")
                }
            }
        }
        
        isScanning = false
        currentScanningCategory = nil
        recommendations = RecommendationEngine.generate(from: scanResults)
    }
    
    @MainActor
    func cleanSelected(category: CleanerCategory? = nil) async {
        isCleaning = true
        isCleaningFinished = false
        var cleanedAmount: Int64 = 0
        
        let categoriesToClean = category != nil ? [category!] : CleanerCategory.allCases
        
        for cat in categoriesToClean {
            if let result = scanResults[cat], let selectedIDsForCat = selectedIDs[cat], !selectedIDsForCat.isEmpty {
                let itemsToClean = result.items.filter { selectedIDsForCat.contains($0.id) }
                let sizeToClean = selectedSizes[cat] ?? 0
                
                // Find corresponding scanner
                if let scanner = scanners.first(where: { $0.category == cat }) {
                    do {
                        try await scanner.delete(items: itemsToClean)
                        cleanedAmount += sizeToClean
                        
                        let remainingItems = result.items.filter { !selectedIDsForCat.contains($0.id) }
                        scanResults[cat] = result.withItems(remainingItems)
                        
                        // Reset selections for this category
                        selectedIDs[cat] = []
                        selectedSizes[cat] = 0
                    } catch {
                        print("Error cleaning \(cat): \(error)")
                    }
                }
            }
        }
        
        lastCleanedSize = cleanedAmount

        if cleanedAmount > 0 {
            var categorySizes: [CleanerCategory: Int64] = [:]
            for cat in categoriesToClean {
                if let size = selectedSizes[cat], size > 0 {
                    categorySizes[cat] = size
                }
            }
            let record = CleaningRecord(totalCleaned: cleanedAmount, categorySizes: categorySizes)
            CleaningHistoryService.shared.addRecord(record)
            cleaningHistory = CleaningHistoryService.shared.recentRecords
        }

        isCleaning = false
        
        if cleanedAmount > 0 {
            withAnimation(.spring()) {
                isCleaningFinished = true
            }
        }
    }
    
    func resetFinishedState() {
        withAnimation {
            isCleaningFinished = false
        }
    }
}
