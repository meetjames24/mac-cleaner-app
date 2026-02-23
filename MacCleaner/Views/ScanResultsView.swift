import SwiftUI
import AppKit

struct CleanableItemRow: View {
    let item: CleanableItem
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Checkbox
            Button(action: onToggle) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(isSelected ? Color.blue : Color.clear)
                        .frame(width: 20, height: 20)
                        .overlay(
                            RoundedRectangle(cornerRadius: 5)
                                .strokeBorder(isSelected ? Color.blue : Color.primary.opacity(0.3), lineWidth: 1.5)
                        )
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .buttonStyle(.plain)
            
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.primary.opacity(0.05))
                    .frame(width: 36, height: 36)
                
                Image(systemName: item.category.iconName)
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
            }
            
            // File info
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)
                    
                    if item.isCloudOnly {
                        Image(systemName: "icloud")
                            .font(.system(size: 10))
                            .foregroundColor(.blue)
                            .help("Cloud-only file (not taking up space)")
                    }
                }
                
                Text(item.path.path)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            
            Spacer()
            
            // Size
            Text(FileSizeFormatter.format(item.size))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.secondary)
            
            // Show in Finder button
            Button(action: {
                NSWorkspace.shared.selectFile(item.path.path, inFileViewerRootedAtPath: item.path.deletingLastPathComponent().path)
            }) {
                Image(systemName: "folder")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
                    .padding(8)
                    .background(
                        Circle()
                            .fill(Color.primary.opacity(0.05))
                    )
            }
            .buttonStyle(.plain)
            .help("Show in Finder")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? Color.blue.opacity(0.08) : Color.clear)
        )
    }
}

struct CategoryHeader: View {
    let category: CleanerCategory
    let totalSize: Int64
    let itemCount: Int
    let allSelected: Bool
    let onToggleAll: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.2), Color.cyan.opacity(0.15)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                
                Image(systemName: category.iconName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(category.rawValue)
                    .font(.system(size: 18, weight: .semibold))
                
                Text("\(itemCount) items")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(FileSizeFormatter.format(totalSize))
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .cyan],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                
                Button(action: onToggleAll) {
                    Text(allSelected ? "Deselect All" : "Select All")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
    }
}

struct EmptyStateView: View {
    let category: CleanerCategory
    let onScan: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.primary.opacity(0.05))
                    .frame(width: 80, height: 80)
                
                Image(systemName: category.iconName)
                    .font(.system(size: 32))
                    .foregroundColor(.secondary)
            }
            
            VStack(spacing: 8) {
                Text("No items found")
                    .font(.system(size: 16, weight: .semibold))
                
                Text("Run a scan to find \(category.rawValue.lowercased()) to clean up.")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: onScan) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass")
                    Text("Scan Now")
                }
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.blue)
                )
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(40)
    }
}

struct ScanResultsView: View {
    @EnvironmentObject var viewModel: CleanerViewModel
    let category: CleanerCategory
    
    // Pagination state
    @State private var displayLimit: Int = 100
    private let pageSize: Int = 100
    
    var body: some View {
        // Cache lookups once per body evaluation
        let result = viewModel.scanResults[category]
        let itemCount = result?.items.count ?? 0
        let totalSize = result?.totalSize ?? 0
        let selectedIDs = viewModel.selectedIDs[category] ?? []
        let selectedSize = viewModel.selectedSizes[category] ?? 0
        
        // Compute displayed items efficiently
        let displayedItems: [CleanableItem] = {
            guard let items = result?.items else { return [] }
            return Array(items.prefix(displayLimit))
        }()
        let hasMoreItems = itemCount > displayLimit
        
        return ZStack {
            VStack(spacing: 0) {
                if let result = result, !result.items.isEmpty {
                    ScrollView {
                        VStack(spacing: 16) {
                            CategoryHeader(
                                category: category,
                                totalSize: totalSize,
                                itemCount: itemCount,
                                allSelected: selectedIDs.count == itemCount,
                                onToggleAll: {
                                    viewModel.toggleAll(for: category)
                                }
                            )
                            
                            VStack(spacing: 4) {
                                LazyVStack(spacing: 0) {
                                    ForEach(displayedItems) { item in
                                        CleanableItemRow(
                                            item: item,
                                            isSelected: selectedIDs.contains(item.id),
                                            onToggle: {
                                                viewModel.toggleSelection(for: item)
                                            }
                                        )
                                        
                                        if item.id != displayedItems.last?.id {
                                            Divider()
                                                .padding(.leading, 72)
                                                .opacity(0.3)
                                        }
                                    }
                                    
                                    // Load more button
                                    if hasMoreItems {
                                        Button(action: {
                                            withAnimation {
                                                displayLimit += pageSize
                                            }
                                        }) {
                                            HStack(spacing: 8) {
                                                Image(systemName: "arrow.down.circle")
                                                Text("Show \(min(pageSize, itemCount - displayLimit)) more (\(itemCount - displayLimit) remaining)")
                                            }
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundColor(.blue)
                                            .padding(.vertical, 16)
                                            .frame(maxWidth: .infinity)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                            )
                        }
                        .padding(24)
                    }
                    
                    // Bottom action bar
                    if !selectedIDs.isEmpty {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(selectedIDs.count) items selected")
                                    .font(.system(size: 13, weight: .medium))
                                Text(FileSizeFormatter.format(selectedSize))
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.blue, .cyan],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            }
                            
                            Spacer()
                            
                            Button(action: {
                                Task {
                                    await viewModel.cleanSelected(category: category)
                                }
                            }) {
                                HStack(spacing: 6) {
                                    if viewModel.isCleaning {
                                        ProgressView().scaleEffect(0.5).brightness(1)
                                    } else {
                                        Image(systemName: "trash")
                                    }
                                    Text("Clean Selected")
                                }
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.red)
                                        .shadow(color: .red.opacity(0.3), radius: 6, x: 0, y: 3)
                                )
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.isCleaning)
                        }
                        .padding(20)
                        .background(
                            Rectangle()
                                .fill(.ultraThinMaterial)
                                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
                        )
                    }
                } else {
                    EmptyStateView(category: category) {
                        Task { await viewModel.startScan() }
                    }
                }
            }
            .blur(radius: viewModel.isCleaningFinished ? 20 : 0)
            
            if viewModel.isCleaningFinished {
                Color.black.opacity(0.2)
                    .edgesIgnoringSafeArea(.all)
                
                ConfettiView()
                
                SuccessView(cleanedSize: viewModel.lastCleanedSize) {
                    viewModel.resetFinishedState()
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .navigationTitle(category.rawValue)
    }
}
