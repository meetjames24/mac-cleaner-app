import SwiftUI

struct SidebarItem: View {
    let title: String
    let icon: String
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(
                    isSelected
                        ? LinearGradient(colors: [.blue, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [.secondary, .secondary], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .frame(width: 20)
            
            Text(title)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .primary : .secondary)
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.blue.opacity(0.12) : Color.clear)
        )
    }
}

struct SidebarSection<Content: View>: View {
    let title: String
    let content: () -> Content
    
    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.secondary.opacity(0.7))
                .tracking(1)
                .padding(.horizontal, 12)
                .padding(.top, 16)
                .padding(.bottom, 4)
            
            content()
        }
    }
}

struct MainView: View {
    @EnvironmentObject var viewModel: CleanerViewModel
    @State private var selectedTab: String = "Dashboard"
    
    var body: some View {
        NavigationView {
            // Custom Sidebar
            VStack(alignment: .leading, spacing: 0) {
                // App Header
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 36, height: 36)
                        
                        Image(systemName: "sparkles")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                    }
                    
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
                
                Divider()
                    .padding(.horizontal, 12)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // Dashboard
                        Button(action: { selectedTab = "Dashboard" }) {
                            SidebarItem(
                                title: "Dashboard",
                                icon: "speedometer",
                                isSelected: selectedTab == "Dashboard"
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 8)
                        .padding(.top, 12)
                        
                        // Cleaning categories
                        SidebarSection("Clean") {
                            ForEach(CleanerCategory.allCases) { category in
                                if category != .duplicates || UserDefaults.standard.bool(forKey: "enableDuplicateScanning") {
                                    Button(action: { selectedTab = category.rawValue }) {
                                        SidebarItem(
                                            title: category.rawValue,
                                            icon: category.iconName,
                                            isSelected: selectedTab == category.rawValue
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .padding(.horizontal, 8)
                                }
                            }
                        }
                        
                        Spacer(minLength: 40)
                        
                        // Settings at bottom
                        Button(action: { selectedTab = "Settings" }) {
                            SidebarItem(
                                title: "Settings",
                                icon: "gear",
                                isSelected: selectedTab == "Settings"
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 8)
                        .padding(.bottom, 16)
                    }
                }
            }
            .frame(minWidth: 200, maxWidth: 220)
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
