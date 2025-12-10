import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .home
    @State private var showCamera = false
    
    enum Tab: String, CaseIterable {
        case home = "house.fill"
        case wardrobe = "hanger"
        case recommendation = "sparkles"
        case settings = "gearshape.fill"
        
        var title: String {
            switch self {
            case .home: return "Today"
            case .wardrobe: return "Wardrobe"
            case .recommendation: return "OOTD"
            case .settings: return "Settings"
            }
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                HomeView(showCamera: $showCamera)
                    .tag(Tab.home)
                
                WardrobeView(showCamera: $showCamera)
                    .tag(Tab.wardrobe)
                
                RecommendationView()
                    .tag(Tab.recommendation)
                
                SettingsView()
                    .tag(Tab.settings)
            }
            
            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab, showCamera: $showCamera)
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraView(isPresented: $showCamera)
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Binding var showCamera: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(ContentView.Tab.allCases, id: \.self) { tab in
                if tab == .recommendation {
                    // Center capture button
                    CaptureButton {
                        showCamera = true
                    }
                    .offset(y: -20)
                }
                
                TabBarButton(tab: tab, isSelected: selectedTab == tab) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 12)
        .padding(.bottom, 28)
        .background(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 20, y: -5)
                .ignoresSafeArea()
        )
    }
}

struct TabBarButton: View {
    let tab: ContentView.Tab
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: tab.rawValue)
                    .font(.system(size: 22, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .accentColor : .gray)
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                
                Text(tab.title)
                    .font(.caption2)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundColor(isSelected ? .accentColor : .gray)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct CaptureButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.accentColor, Color.accentColor.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 64, height: 64)
                    .shadow(color: .accentColor.opacity(0.4), radius: 10, y: 5)
                
                Image(systemName: "camera.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

#Preview {
    ContentView()
        .environmentObject(WardrobeManager())
        .environmentObject(WeatherService())
        .environmentObject(LocationManager())
        .environmentObject(AIService())
}
