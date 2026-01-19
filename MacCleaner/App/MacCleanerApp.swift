import SwiftUI

@main
struct MacCleanerApp: App {
    @StateObject private var cleanerViewModel = CleanerViewModel()
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(cleanerViewModel)
                .frame(minWidth: 800, minHeight: 500)
        }
        .windowStyle(.hiddenTitleBar)
    }
}
