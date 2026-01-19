import SwiftUI

struct SettingsSection<Content: View>: View {
    let title: String
    let content: () -> Content
    
    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.secondary)
                .tracking(1)
            
            VStack(spacing: 0) {
                content()
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
            )
        }
    }
}

struct SettingsRow<Trailing: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String?
    let trailing: () -> Trailing
    
    init(
        icon: String,
        iconColor: Color = .blue,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder trailing: @escaping () -> Trailing
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
    }
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 28, height: 28)
                
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            trailing()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String?
    @Binding var isOn: Bool
    
    var body: some View {
        SettingsRow(icon: icon, iconColor: iconColor, title: title, subtitle: subtitle) {
            Toggle("", isOn: $isOn)
                .toggleStyle(.switch)
                .labelsHidden()
        }
    }
}

struct HelperStatusCard: View {
    @ObservedObject var helper = HelperConnection.shared
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(helper.isInstalled ? Color.green.opacity(0.15) : Color.orange.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: helper.isInstalled ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                    .font(.system(size: 20))
                    .foregroundColor(helper.isInstalled ? .green : .orange)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Privileged Helper")
                    .font(.system(size: 14, weight: .semibold))
                
                if let error = helper.errorMessage {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                } else {
                    Text(helper.isInstalled ? "Installed and ready for system-level cleaning" : "Required for cleaning system caches")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: { helper.install() }) {
                Group {
                    if helper.isInstalling {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Text(helper.isInstalled ? "Reinstall" : "Install")
                            .font(.system(size: 12, weight: .semibold))
                    }
                }
                .foregroundColor(helper.isInstalled ? .primary : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(helper.isInstalled ? Color.primary.opacity(0.1) : Color.blue)
                )
            }
            .buttonStyle(.plain)
            .disabled(helper.isInstalling)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            helper.isInstalled ? Color.green.opacity(0.3) : Color.orange.opacity(0.3),
                            lineWidth: 1
                        )
                )
        )
        .onAppear {
            helper.checkIfInstalled()
        }
    }
}

struct SettingsView: View {
    @AppStorage("enableDuplicateScanning") private var enableDuplicateScanning = false
    @State private var launchAtLogin = false
    @State private var autoScan = true
    @State private var ignoreSystemFiles = true
    @State private var shareUsageData = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Text("Settings")
                    .font(.system(size: 28, weight: .bold))
                
                // Helper status
                HelperStatusCard()
                
                // General settings
                SettingsSection("General") {
                    SettingsToggleRow(
                        icon: "power",
                        iconColor: .green,
                        title: "Launch at Login",
                        subtitle: "Start Mac Cleaner when you log in",
                        isOn: $launchAtLogin
                    )
                    
                    Divider().padding(.leading, 56)
                    
                    SettingsToggleRow(
                        icon: "calendar.badge.clock",
                        iconColor: .blue,
                        title: "Weekly Auto-Scan",
                        subtitle: "Automatically scan for junk files",
                        isOn: $autoScan
                    )
                    
                    Divider().padding(.leading, 56)
                    
                    SettingsToggleRow(
                        icon: "lock.shield",
                        iconColor: .purple,
                        title: "Ignore System Files",
                        subtitle: "Skip protected system directories",
                        isOn: $ignoreSystemFiles
                    )
                }
                
                // Scanning preferences
                SettingsSection("Scanning") {
                    SettingsRow(
                        icon: "doc.badge.gearshape",
                        iconColor: .orange,
                        title: "Large File Threshold",
                        subtitle: "Files larger than this are flagged"
                    ) {
                        Text("100 MB")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Divider().padding(.leading, 56)
                    
                    SettingsRow(
                        icon: "clock.arrow.circlepath",
                        iconColor: .teal,
                        title: "Old Downloads Age",
                        subtitle: "Files older than this in Downloads"
                    ) {
                        Text("30 days")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Divider().padding(.leading, 56)
                    
                    SettingsToggleRow(
                        icon: "doc.on.doc",
                        iconColor: .blue,
                        title: "Duplicate Detection",
                        subtitle: "Find identical files (Slower scan)",
                        isOn: $enableDuplicateScanning
                    )
                }
                
                // Privacy
                SettingsSection("Privacy") {
                    SettingsToggleRow(
                        icon: "chart.bar",
                        iconColor: .pink,
                        title: "Share Anonymous Data",
                        subtitle: "Help improve Mac Cleaner",
                        isOn: $shareUsageData
                    )
                }
                
                // About
                SettingsSection("About") {
                    SettingsRow(
                        icon: "info.circle",
                        iconColor: .gray,
                        title: "Version",
                        subtitle: nil
                    ) {
                        Text("1.0.0 Pro")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    
                    Divider().padding(.leading, 56)
                    
                    SettingsRow(
                        icon: "doc.text",
                        iconColor: .gray,
                        title: "License",
                        subtitle: nil
                    ) {
                        Text("Registered")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.green)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.green.opacity(0.15))
                            )
                    }
                }
                
                Spacer(minLength: 40)
            }
            .padding(32)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .navigationTitle("Settings")
    }
}
