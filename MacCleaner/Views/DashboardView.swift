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
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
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
        .glassCard()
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
    @State private var displayedSize: Int64 = 0
    @State private var counterTimer: Timer?

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.lg) {
            ZStack {
                // HeroIllustration behind text
                HeroIllustration(
                    isScanning: isScanning,
                    isClean: !isScanning && !isCleaning && size == 0 && displayedSize == 0,
                    scanProgress: scanProgress
                )

                VStack(spacing: 4) {
                    if isScanning || isCleaning {
                        // Scanning/Cleaning state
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

                        if let category = currentCategory, !isCleaning {
                            Text(category.rawValue)
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.secondary)
                                .padding(.top, DesignSystem.Spacing.md)
                                .transition(.opacity)
                        }
                    } else {
                        // Results state with animated counter
                        Text(FileSizeFormatter.format(displayedSize))
                            .font(.system(size: 72, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                displayedSize > 0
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
                            .onChange(of: size) {
                                animateCounter(to: size)
                            }

                        Text(displayedSize > 0 ? "READY TO CLEAN" : "SCAN TO FIND JUNK")
                            .font(.system(size: 13, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            if !isScanning && !isCleaning {
                HStack(spacing: DesignSystem.Spacing.md) {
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
        .onAppear {
            displayedSize = size
        }
    }

    private func animateCounter(to target: Int64) {
        counterTimer?.invalidate()
        let start = displayedSize
        let diff = target - start
        guard diff != 0 else { return }

        let steps = 20
        let stepDuration = 0.02
        var currentStep = 0

        counterTimer = Timer.scheduledTimer(withTimeInterval: stepDuration, repeats: true) { timer in
            currentStep += 1
            let progress = Double(currentStep) / Double(steps)
            let easedProgress = 1 - pow(1 - progress, 3) // ease-out cubic

            displayedSize = start + Int64(Double(diff) * easedProgress)

            if currentStep >= steps {
                timer.invalidate()
                displayedSize = target
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    numberScale = 1.05
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring()) {
                        numberScale = 1.0
                    }
                }
            }
        }
    }
}

// MARK: - Smart Recommendations Bar

struct SmartRecommendationsBar: View {
    let recommendations: [Recommendation]
    @State private var isVisible = false

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            Text("Smart Recommendations")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DesignSystem.Spacing.sm) {
                    ForEach(recommendations) { rec in
                        RecommendationCard(recommendation: rec)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.vertical, 2)
            }
        }
        .opacity(isVisible ? 1 : 0)
        .offset(y: isVisible ? 0 : 20)
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                isVisible = true
            }
        }
    }
}

struct RecommendationCard: View {
    let recommendation: Recommendation

    var body: some View {
        HStack(spacing: 0) {
            // Colored left border
            RoundedRectangle(cornerRadius: 2)
                .fill(DesignSystem.CategoryColors.primaryColor(for: recommendation.category))
                .frame(width: 4)
                .padding(.vertical, DesignSystem.Spacing.xs)

            HStack(spacing: DesignSystem.Spacing.sm) {
                CategoryIcon(category: recommendation.category, size: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text(recommendation.message)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(recommendation.actionLabel)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(DesignSystem.CategoryColors.primaryColor(for: recommendation.category))
                }
            }
            .padding(.horizontal, DesignSystem.Spacing.sm)
            .padding(.vertical, DesignSystem.Spacing.sm)
        }
        .frame(width: 240)
        .glassCard(cornerRadius: DesignSystem.Radius.medium)
    }
}

// MARK: - Scan History Widget

struct ScanHistoryWidget: View {
    let cleaningHistory: [CleaningRecord]

    private var maxCleaned: Int64 {
        cleaningHistory.map { $0.totalCleaned }.max() ?? 1
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spacing.sm) {
            HStack {
                Text("Recent Cleanings")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                Spacer()
                Text("Total recovered this month: \(FileSizeFormatter.format(CleaningHistoryService.shared.totalCleanedThisMonth))")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.8))
            }

            HStack(alignment: .bottom, spacing: DesignSystem.Spacing.xs) {
                ForEach(cleaningHistory.reversed()) { record in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [Color.blue, Color.cyan],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(
                                maxWidth: .infinity,
                                minHeight: 8,
                                maxHeight: max(8, CGFloat(Double(record.totalCleaned) / Double(maxCleaned)) * 60)
                            )

                        Text(shortDate(record.date))
                            .font(.system(size: 9))
                            .foregroundColor(.secondary.opacity(0.6))
                    }
                }
            }
            .frame(height: 80)
            .padding(.top, 4)
        }
        .padding(DesignSystem.Spacing.md)
        .glassCard()
    }

    private func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: date)
    }
}

// MARK: - Category Card

struct CategoryCard: View {
    let category: CleanerCategory
    let size: Int64?
    @State private var isHovered = false

    var body: some View {
        VStack(spacing: DesignSystem.Spacing.sm) {
            CategoryIcon(category: category, size: 48)

            Text(category.rawValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
                .lineLimit(1)

            if let size = size {
                Text(FileSizeFormatter.format(size))
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            } else {
                Text("\u{2014}")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .glassCard()
        .scaleEffect(isHovered ? 1.04 : 1.0)
        .shadow(color: isHovered ? Color.blue.opacity(0.15) : Color.clear, radius: 12, x: 0, y: 6)
        .animation(.easeOut(duration: 0.2), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Dashboard View

struct DashboardView: View {
    @EnvironmentObject var viewModel: CleanerViewModel

    var body: some View {
        GeometryReader { geometry in
            let contentWidth = geometry.size.width
            let isNarrow = contentWidth < 500
            let maxContentWidth: CGFloat = min(600, contentWidth - 80)

            ZStack {
                ScrollView {
                    VStack(spacing: isNarrow ? DesignSystem.Spacing.lg : DesignSystem.Spacing.xl) {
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
                        .padding(.top, isNarrow ? 10 : 20)

                        // Smart recommendations bar
                        if !viewModel.recommendations.isEmpty {
                            SmartRecommendationsBar(recommendations: viewModel.recommendations)
                                .frame(maxWidth: maxContentWidth)
                        }

                        // Disk usage bar
                        DiskUsageBar(
                            cleanableSize: viewModel.totalCleanableSize
                        )
                        .frame(maxWidth: maxContentWidth)

                        // Scan history widget
                        if !viewModel.cleaningHistory.isEmpty {
                            ScanHistoryWidget(cleaningHistory: viewModel.cleaningHistory)
                                .frame(maxWidth: maxContentWidth)
                        }

                        // Category grid - adaptive columns based on available width
                        VStack(alignment: .leading, spacing: DesignSystem.Spacing.md) {
                            Text("Categories")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.secondary)

                            LazyVGrid(
                                columns: [GridItem(.adaptive(minimum: isNarrow ? 100 : 120), spacing: 12)],
                                spacing: 12
                            ) {
                                ForEach(CleanerCategory.allCases) { category in
                                    CategoryCard(
                                        category: category,
                                        size: viewModel.scanResults[category]?.totalSize
                                    )
                                }
                            }
                        }
                        .frame(maxWidth: maxContentWidth)
                    }
                    .padding(isNarrow ? 20 : 40)
                    .frame(maxWidth: .infinity)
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
        }
        .background(Color(nsColor: .windowBackgroundColor))
    }
}
