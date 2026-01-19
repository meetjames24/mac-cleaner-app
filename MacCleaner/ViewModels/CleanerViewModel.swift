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
        
        let totalScanners = Double(scanners.count)
        var completedCount = 0.0
        
        // Move scanning to background thread to prevent UI stalling
        for scanner in scanners {
            currentScanningCategory = scanner.category
            
            print("Starting scan for: \(scanner.category.rawValue)")
            
            do {
                // Use Task.detached to ensure this runs on a background thread
                let items = try await Task.detached(priority: .userInitiated) {
                    try await scanner.scan()
                }.value
                
                let result = ScanResult(category: scanner.category, items: items)
                scanResults[scanner.category] = result
                
                // Pre-select all by default efficiently
                selectedIDs[scanner.category] = Set(items.map { $0.id })
                selectedSizes[scanner.category] = result.totalSize
                
                print("Completed scan for: \(scanner.category.rawValue) - found \(items.count) items")
            } catch {
                print("Error scanning \(scanner.category): \(error)")
            }
            
            completedCount += 1.0
            withAnimation(.easeInOut) {
                scanProgress = completedCount / totalScanners
            }
        }
        
        isScanning = false
        currentScanningCategory = nil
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
                        
                        var updatedResult = result
                        updatedResult.items.removeAll { selectedIDsForCat.contains($0.id) }
                        scanResults[cat] = updatedResult
                        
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
