import SwiftUI

@main
struct QYooApp: App {
    @StateObject private var dataController = DataController()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("trialStartDate") private var trialStartDate: Double = Date().timeIntervalSince1970
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
                    .environment(\.managedObjectContext, dataController.container.viewContext)
                    .environmentObject(dataController)
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .environmentObject(dataController)
            }
        }
    }
}