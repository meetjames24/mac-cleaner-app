import SwiftUI

struct SidebarItem: View {
    let title: String
    let icon: String
    let isSelected: Bool
    var scanResultSize: Int64? = nil
    var isCompact: Bool = false

    var body: some View {
        HStack(spacing: isCompact ? 0 : 12) {
            Image(systemName: icon)
                .font(.system(size: isCompact ? 16 : 14, weight: .medium))
                .foregroundStyle(
                    isSelected
                        ? LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [.secondary, .secondary], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: isCompact ? 28 : 20)

            if !isCompact {
                Text(title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .primary : .secondary)

                Spacer()

                if let size = scanResultSize {
                    Text(FileSizeFormatter.format(size))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.blue))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: isCompact ? .center : .leading)
        .padding(.horizontal, isCompact ? 4 : 12)
        .padding(.vertical, 8)
        .background(
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.blue.opacity(0.12) : Color.clear)

                // Left-edge highlight bar for selected item
                if isSelected {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 3)
                        .padding(.vertical, 4)
                }
            }
        )
        .help(isCompact ? title : "")
    }
}

struct SidebarSection<Content: View>: View {
    let title: String
    var isCompact: Bool = false
    let content: () -> Content

    init(_ title: String, isCompact: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.isCompact = isCompact
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if isCompact {
                Divider()
                    .padding(.horizontal, 8)
                    .padding(.top, 12)
                    .padding(.bottom, 4)
            } else {
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.secondary.opacity(0.7))
                    .tracking(1)
                    .padding(.horizontal, 12)
                    .padding(.top, 16)
                    .padding(.bottom, 4)
            }

            content()
        }
    }
}

struct MainView: View {
    @EnvironmentObject var viewModel: CleanerViewModel
    @State private var selectedTab: String = "Dashboard"

    var body: some View {
        GeometryReader { geometry in
            let isCompact = geometry.size.width < 900

            NavigationView {
                // Custom Sidebar
                VStack(alignment: .leading, spacing: 0) {
                    // App Header with AppLogo
                    if isCompact {
                        VStack(spacing: 0) {
                            AppLogo(size: 32)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                    } else {
                        HStack(spacing: 10) {
                            AppLogo(size: 36)

                            VStack(alignment: .leading, spacing: 1) {
                                Text("Mac Cleaner")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Pro")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(.blue)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 20)
                    }

                    Divider()
                        .padding(.horizontal, isCompact ? 8 : 12)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            // Dashboard
                            Button(action: { selectedTab = "Dashboard" }) {
                                SidebarItem(
                                    title: "Dashboard",
                                    icon: "speedometer",
                                    isSelected: selectedTab == "Dashboard",
                                    isCompact: isCompact
                                )
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, isCompact ? 4 : 8)
                            .padding(.top, 12)

                            // Cleaning categories
                            SidebarSection("Clean", isCompact: isCompact) {
                                ForEach(CleanerCategory.allCases) { category in
                                    if category != .duplicates || UserDefaults.standard.bool(forKey: "enableDuplicateScanning") {
                                        Button(action: { selectedTab = category.rawValue }) {
                                            SidebarItem(
                                                title: category.rawValue,
                                                icon: category.iconName,
                                                isSelected: selectedTab == category.rawValue,
                                                scanResultSize: viewModel.scanResults[category]?.totalSize,
                                                isCompact: isCompact
                                            )
                                        }
                                        .buttonStyle(.plain)
                                        .padding(.horizontal, isCompact ? 4 : 8)
                                    }
                                }
                            }

                            Spacer(minLength: 40)

                            // Settings at bottom
                            Button(action: { selectedTab = "Settings" }) {
                                SidebarItem(
                                    title: "Settings",
                                    icon: "gear",
                                    isSelected: selectedTab == "Settings",
                                    isCompact: isCompact
                                )
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, isCompact ? 4 : 8)
                            .padding(.bottom, 16)
                        }
                    }
                }
                .frame(width: isCompact ? 60 : 220)
                .background(.ultraThinMaterial)

                // Detail View
                Group {
                    if selectedTab == "Dashboard" {
                        DashboardView()
                    } else if selectedTab == "Settings" {
                        SettingsView()
                    } else if let category = CleanerCategory.allCases.first(where: { $0.rawValue == selectedTab }) {
                        ScanResultsView(category: category)
                    } else {
                        DashboardView()
                    }
                }
            }
            .navigationViewStyle(.columns)
        }
    }
}
