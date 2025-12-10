import SwiftUI

struct HomeView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @EnvironmentObject var weatherService: WeatherService
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var aiService: AIService
    
    @Binding var showCamera: Bool
    
    @State private var showRecommendation = false
    @StateObject private var outfitGenerator = OutfitGenerator()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with greeting
                    headerSection
                    
                    // Weather Card
                    WeatherCard(weather: weatherService.currentWeather)
                        .onTapGesture {
                            if let location = locationManager.location {
                                Task {
                                    await weatherService.fetchWeather(for: location)
                                }
                            }
                        }
                    
                    // Today's Recommendation
                    todayRecommendationSection
                    
                    // Quick Actions
                    quickActionsSection
                    
                    // Recent Items
                    if !wardrobeManager.recentlyAddedItems.isEmpty {
                        recentItemsSection
                    }
                    
                    // Wardrobe Stats
                    wardrobeStatsSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCamera = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .onAppear {
                setupLocation()
            }
            .sheet(isPresented: $showRecommendation) {
                RecommendationView()
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(greetingText)
                .font(DesignSystem.Typography.title1)
                .foregroundColor(.primary)
            
            Text(dateString)
                .font(DesignSystem.Typography.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Today's Recommendation
    private var todayRecommendationSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Today's OOTD")
                    .font(DesignSystem.Typography.title3)
                
                Spacer()
                
                Button("See More") {
                    showRecommendation = true
                }
                .font(DesignSystem.Typography.callout)
            }
            
            if outfitGenerator.isGenerating {
                loadingCard
            } else if let recommendation = outfitGenerator.recommendations.first {
                NavigationLink {
                    OutfitPreviewView(recommendation: recommendation)
                } label: {
                    OutfitCard(recommendation: recommendation)
                }
                .buttonStyle(.plain)
            } else {
                emptyRecommendationCard
            }
        }
    }
    
    private var loadingCard: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color(.secondarySystemBackground))
            .frame(height: 200)
            .overlay {
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Generating outfit...")
                        .font(DesignSystem.Typography.callout)
                        .foregroundColor(.secondary)
                }
            }
    }
    
    private var emptyRecommendationCard: some View {
        Button {
            generateRecommendation()
        } label: {
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [Color.accentColor.opacity(0.8), Color.accentColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(height: 200)
                .overlay {
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                        
                        Text("Get Today's Outfit")
                            .font(DesignSystem.Typography.headline)
                            .foregroundColor(.white)
                        
                        Text("Based on weather & your wardrobe")
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
        }
        .buttonStyle(BounceButtonStyle())
    }
    
    // MARK: - Quick Actions
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(DesignSystem.Typography.title3)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    icon: "camera.fill",
                    title: "Add Item",
                    color: .blue
                ) {
                    showCamera = true
                }
                
                QuickActionButton(
                    icon: "sparkles",
                    title: "Get OOTD",
                    color: .purple
                ) {
                    generateRecommendation()
                }
                
                QuickActionButton(
                    icon: "heart.fill",
                    title: "Favorites",
                    color: .pink
                ) {
                    // Navigate to favorites
                }
            }
        }
    }
    
    // MARK: - Recent Items
    private var recentItemsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recently Added")
                    .font(DesignSystem.Typography.title3)
                
                Spacer()
                
                NavigationLink("See All") {
                    WardrobeView(showCamera: $showCamera)
                }
                .font(DesignSystem.Typography.callout)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(wardrobeManager.recentlyAddedItems.prefix(5)) { item in
                        NavigationLink {
                            ClothingDetailView(item: item)
                        } label: {
                            ClothingCard(item: item, style: .compact)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
    
    // MARK: - Wardrobe Stats
    private var wardrobeStatsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Wardrobe")
                .font(DesignSystem.Typography.title3)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                StatCard(
                    title: "Total Items",
                    value: "\(wardrobeManager.totalItemCount)",
                    icon: "hanger",
                    color: .blue
                )
                
                StatCard(
                    title: "Categories",
                    value: "\(wardrobeManager.categoryStats.count)",
                    icon: "square.grid.2x2",
                    color: .purple
                )
                
                StatCard(
                    title: "Favorites",
                    value: "\(wardrobeManager.favoriteItems.count)",
                    icon: "heart.fill",
                    color: .pink
                )
                
                StatCard(
                    title: "Unworn",
                    value: "\(wardrobeManager.unwornItems.count)",
                    icon: "tag",
                    color: .orange
                )
            }
        }
    }
    
    // MARK: - Helpers
    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default: return "Good Night"
        }
    }
    
    private var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }
    
    private func setupLocation() {
        if locationManager.needsPermission {
            locationManager.requestPermission()
        } else if locationManager.hasPermission {
            locationManager.requestLocation()
        }
        
        // Fetch weather when location is available
        if let location = locationManager.location {
            Task {
                await weatherService.fetchWeather(for: location)
            }
        }
    }
    
    private func generateRecommendation() {
        let context = SceneContext(
            weather: weatherService.currentWeather,
            occasion: .casual,
            companion: .alone,
            timeOfDay: .current()
        )
        
        Task {
            _ = await outfitGenerator.generateRecommendations(
                context: context,
                wardrobe: wardrobeManager.items
            )
        }
    }
}

// MARK: - Quick Action Button
struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                    .overlay {
                        Image(systemName: icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(color)
                    }
                
                Text(title)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
        }
        .buttonStyle(BounceButtonStyle())
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(value)
                    .font(DesignSystem.Typography.title2)
                    .foregroundColor(.primary)
                
                Text(title)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

#Preview {
    HomeView(showCamera: .constant(false))
        .environmentObject(WardrobeManager())
        .environmentObject(WeatherService())
        .environmentObject(LocationManager.preview)
        .environmentObject(AIService())
}
