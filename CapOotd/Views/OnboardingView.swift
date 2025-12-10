import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var locationManager: LocationManager
    @Binding var hasCompletedOnboarding: Bool
    
    @State private var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            image: "tshirt.fill",
            title: "Build Your Wardrobe",
            description: "Snap photos of your clothes and let AI automatically categorize them. Build a digital wardrobe that's always with you.",
            color: .blue
        ),
        OnboardingPage(
            image: "sparkles",
            title: "Smart Recommendations",
            description: "Get personalized outfit suggestions based on weather, occasion, and who you're meeting. Always dress your best.",
            color: .purple
        ),
        OnboardingPage(
            image: "sun.max.fill",
            title: "Weather-Aware Styling",
            description: "We check the local weather to ensure your outfit keeps you comfortable all day long.",
            color: .orange
        ),
        OnboardingPage(
            image: "person.crop.rectangle.stack",
            title: "Preview Your Look",
            description: "See your complete outfit before getting dressed. Mix and match items to create the perfect look.",
            color: .pink
        )
    ]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    pages[currentPage].color.opacity(0.3),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Bottom Section
                VStack(spacing: 24) {
                    // Page Indicators
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(currentPage == index ? pages[currentPage].color : Color(.tertiarySystemFill))
                                .frame(width: currentPage == index ? 24 : 8, height: 8)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }
                    
                    // Buttons
                    VStack(spacing: 12) {
                        if currentPage == pages.count - 1 {
                            // Get Started Button
                            Button {
                                completeOnboarding()
                            } label: {
                                Text("Get Started")
                                    .font(DesignSystem.Typography.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(pages[currentPage].color)
                                    .cornerRadius(16)
                            }
                            .buttonStyle(BounceButtonStyle())
                        } else {
                            // Continue Button
                            Button {
                                withAnimation {
                                    currentPage += 1
                                }
                            } label: {
                                Text("Continue")
                                    .font(DesignSystem.Typography.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(pages[currentPage].color)
                                    .cornerRadius(16)
                            }
                            .buttonStyle(BounceButtonStyle())
                        }
                        
                        // Skip Button
                        if currentPage < pages.count - 1 {
                            Button {
                                completeOnboarding()
                            } label: {
                                Text("Skip")
                                    .font(DesignSystem.Typography.callout)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func completeOnboarding() {
        // Request location permission
        if locationManager.needsPermission {
            locationManager.requestPermission()
        }
        
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Onboarding Page Model
struct OnboardingPage {
    let image: String
    let title: String
    let description: String
    let color: Color
}

// MARK: - Onboarding Page View
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Animated Icon
            ZStack {
                // Background circles
                ForEach(0..<3) { index in
                    Circle()
                        .fill(page.color.opacity(0.1 - Double(index) * 0.03))
                        .frame(width: CGFloat(200 + index * 40), height: CGFloat(200 + index * 40))
                        .scaleEffect(isAnimating ? 1.1 : 1.0)
                        .animation(
                            .easeInOut(duration: 2)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.2),
                            value: isAnimating
                        )
                }
                
                // Icon
                Image(systemName: page.image)
                    .font(.system(size: 80))
                    .foregroundColor(page.color)
                    .scaleEffect(isAnimating ? 1.05 : 1.0)
                    .animation(
                        .easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true),
                        value: isAnimating
                    )
            }
            .frame(height: 280)
            
            // Text Content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(DesignSystem.Typography.title1)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(DesignSystem.Typography.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            
            Spacer()
            Spacer()
        }
        .onAppear {
            isAnimating = true
        }
    }
}

// MARK: - Location Permission View
struct LocationPermissionView: View {
    @EnvironmentObject var locationManager: LocationManager
    let onContinue: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.1))
                    .frame(width: 160, height: 160)
                
                Image(systemName: "location.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
            }
            
            // Text
            VStack(spacing: 12) {
                Text("Enable Location")
                    .font(DesignSystem.Typography.title2)
                
                Text("We use your location to provide accurate weather data and outfit recommendations tailored to your local conditions.")
                    .font(DesignSystem.Typography.callout)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            
            // Buttons
            VStack(spacing: 12) {
                Button {
                    locationManager.requestPermission()
                    onContinue()
                } label: {
                    Text("Enable Location")
                        .font(DesignSystem.Typography.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(16)
                }
                
                Button {
                    onContinue()
                } label: {
                    Text("Not Now")
                        .font(DesignSystem.Typography.callout)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
    }
}

#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
        .environmentObject(LocationManager())
}
