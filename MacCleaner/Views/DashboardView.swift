import SwiftUI

struct DiskUsageBar: View {
    @State private var totalSize: Int64 = 500 * 1024 * 1024 * 1024 // Default
    @State private var usedSize: Int64 = 0
    let cleanableSize: Int64
    
    var usedPercentage: CGFloat {
        guard totalSize > 0 else { return 0 }
        return CGFloat(Double(usedSize - cleanableSize) / Double(totalSize))
    }
    
    var cleanablePercentage: CGFloat {
        guard totalSize > 0 else { return 0 }
        return CGFloat(Double(cleanableSize) / Double(totalSize))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Storage")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(FileSizeFormatter.format(usedSize)) of \(FileSizeFormatter.format(totalSize)) used")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.primary.opacity(0.08))
                    
                    // Used space (gray)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color.gray.opacity(0.4), Color.gray.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geometry.size.width * (usedPercentage + cleanablePercentage)))
                    
                    // Cleanable overlay (gradient)
                    HStack(spacing: 0) {
                        Spacer()
                            .frame(width: max(0, geometry.size.width * usedPercentage))
                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue, Color.cyan],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(0, geometry.size.width * cleanablePercentage))
                    }
                }
            }
            .frame(height: 12)
            
            HStack(spacing: 20) {
                LegendItem(color: .gray.opacity(0.4), label: "Used")
                LegendItem(color: .blue, label: "Cleanable")
                LegendItem(color: .primary.opacity(0.08), label: "Free")
            }
            .font(.system(size: 11))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
        )
        .onAppear {
            updateDiskInfo()
        }
    }
    
    private func updateDiskInfo() {
        let fileManager = FileManager.default
        let path = "/"
        do {
            let attributes = try fileManager.attributesOfFileSystem(forPath: path)
            if let total = attributes[.systemSize] as? Int64,
               let free = attributes[.systemFreeSize] as? Int64 {
                self.totalSize = total
                self.usedSize = total - free
            }
        } catch {
            print("Error getting disk info: \(error) at path \(path)")
        }
    }
}

struct LegendItem: View {
    let color: Color
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .foregroundColor(.secondary)
        }
    }
}

struct HeroSection: View {
    let size: Int64
    let isScanning: Bool
    let isCleaning: Bool
    let scanProgress: Double
    let currentCategory: CleanerCategory?
    let onScan: () -> Void
    let onClean: () -> Void
    
    @State private var numberScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                // Ambient glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.blue.opacity(0.25), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 150
                        )
                    )
                    .frame(width: 300, height: 300)
                    .blur(radius: 40)
                    .scaleEffect(isScanning ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isScanning)
                
                VStack(spacing: 4) {
                    if isScanning || isCleaning {
                        // Scanning/Cleaning state
                        ZStack {
                            Circle()
                                .stroke(Color.primary.opacity(0.1), lineWidth: 8)
                                .frame(width: 140, height: 140)
                            
                            Circle()
                                .trim(from: 0, to: isCleaning ? 1.0 : scanProgress)
                                .stroke(
                                    LinearGradient(
                                        colors: [.blue, .cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                )
                                .frame(width: 140, height: 140)
                                .rotationEffect(.degrees(-90))
                                .animation(.easeInOut(duration: 0.3), value: scanProgress)
                            
                            VStack(spacing: 2) {
                                if isCleaning {
                                    ProgressView()
                                        .scaleEffect(1.2)
                                } else {
                                    Text("\(Int(scanProgress * 100))%")
                                        .font(.system(size: 36, weight: .bold, design: .rounded))
                                }
                                Text(isCleaning ? "Cleaning" : "Scanning")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if let category = currentCategory, !isCleaning {
                            Text(category.rawValue)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                                .padding(.top, 16)
                                .transition(.opacity)
                        }
                    } else {
                        // Results state
                        Text(FileSizeFormatter.format(size))
                            .font(.system(size: 72, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                size > 0
                                    ? LinearGradient(
                                        colors: [.blue, .cyan],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    : LinearGradient(
                                        colors: [.secondary, .secondary],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                            )
                            .scaleEffect(numberScale)
                            .onChange(of: size) { newValue in
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                                    numberScale = 1.05
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation(.spring()) {
                                        numberScale = 1.0
                                    }
                                }
                            }
                        
                        Text(size > 0 ? "READY TO CLEAN" : "SCAN TO FIND JUNK")
                            .font(.system(size: 13, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if !isScanning && !isCleaning {
                HStack(spacing: 16) {
                    Button(action: onScan) {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                            Text(size > 0 ? "Re-scan" : "Start Scan")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(Color.primary.opacity(0.1), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    
                    if size > 0 {
                        Button(action: onClean) {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                Text("Clean Now")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color.blue, Color.blue.opacity(0.8)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .transition(.opacity.combined(with: .scale))
            }
        }
    }
}

struct CategoryCard: View {
    let category: CleanerCategory
    let size: Int64?
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.15), Color.cyan.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                
                Image(systemName: category.iconName)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            Text(category.rawValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
                .lineLimit(1)
            
            if let size = size {
                Text(FileSizeFormatter.format(size))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            } else {
                Text("—")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color.primary.opacity(0.05), lineWidth: 1)
                )
        )
    }
}

struct DashboardView: View {
    @EnvironmentObject var viewModel: CleanerViewModel
    
    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Hero section
                    HeroSection(
                        size: viewModel.totalCleanableSize,
                        isScanning: viewModel.isScanning,
                        isCleaning: viewModel.isCleaning,
                        scanProgress: viewModel.scanProgress,
                        currentCategory: viewModel.currentScanningCategory,
                        onScan: {
                            Task { await viewModel.startScan() }
                        },
                        onClean: {
                            Task { await viewModel.cleanSelected() }
                        }
                    )
                    .padding(.top, 20)
                    
                    // Disk usage bar
                    DiskUsageBar(
                        cleanableSize: viewModel.totalCleanableSize
                    )
                    .frame(maxWidth: 600)
                    
                    // Category grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Categories")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.secondary)
                        
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
                            ForEach(CleanerCategory.allCases) { category in
                                CategoryCard(
                                    category: category,
                                    size: viewModel.scanResults[category]?.totalSize
                                )
                            }
                        }
                    }
                    .frame(maxWidth: 600)
                }
                .padding(40)
            }
            .blur(radius: viewModel.isCleaningFinished ? 20 : 0)
            .disabled(viewModel.isCleaningFinished)
            
            if viewModel.isCleaningFinished {
                Color.black.opacity(0.2)
                    .edgesIgnoringSafeArea(.all)
                    .transition(.opacity)
                
                ConfettiView()
                
                SuccessView(cleanedSize: viewModel.lastCleanedSize) {
                    viewModel.resetFinishedState()
                }
                .transition(.asymmetric(insertion: .scale.combined(with: .opacity), removal: .opacity))
            }
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
