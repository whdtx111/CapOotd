import SwiftUI

@main
struct CapOotdApp: App {
    @StateObject private var wardrobeManager = WardrobeManager()
    @StateObject private var weatherService = WeatherService()
    @StateObject private var locationManager = LocationManager()
    @StateObject private var aiService = AIService()
    
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
                    .environmentObject(wardrobeManager)
                    .environmentObject(weatherService)
                    .environmentObject(locationManager)
                    .environmentObject(aiService)
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
                    .environmentObject(locationManager)
            }
        }
    }
}
