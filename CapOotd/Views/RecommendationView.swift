import SwiftUI

struct RecommendationView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @EnvironmentObject var weatherService: WeatherService
    @EnvironmentObject var locationManager: LocationManager
    @EnvironmentObject var aiService: AIService
    
    @StateObject private var outfitGenerator = OutfitGenerator()
    
    @State private var selectedOccasion: Occasion = .casual
    @State private var selectedCompanion: CompanionType = .alone
    @State private var selectedTimeOfDay: TimeOfDay = .current()
    @State private var isGenerating = false
    @State private var showContextSheet = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Context Selector
                    contextSection
                    
                    // Weather Summary
                    if let weather = weatherService.currentWeather {
                        weatherSummaryCard(weather)
                    }
                    
                    // Generate Button
                    generateButton
                    
                    // Recommendations
                    if !outfitGenerator.recommendations.isEmpty {
                        recommendationsSection
                    } else if !isGenerating {
                        emptyStateView
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("OOTD")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showContextSheet = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                }
            }
            .sheet(isPresented: $showContextSheet) {
                ContextEditorSheet(
                    occasion: $selectedOccasion,
                    companion: $selectedCompanion,
                    timeOfDay: $selectedTimeOfDay
                )
            }
        }
    }
    
    // MARK: - Context Section
    private var contextSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("What's your plan?")
                .font(DesignSystem.Typography.title3)
            
            // Occasion Pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Occasion.allCases) { occasion in
                        OccasionPill(
                            occasion: occasion,
                            isSelected: selectedOccasion == occasion
                        ) {
                            withAnimation {
                                selectedOccasion = occasion
                            }
                        }
                    }
                }
            }
            
            // Quick Context Row
            HStack(spacing: 12) {
                // Companion
                ContextChip(
                    icon: selectedCompanion.icon,
                    title: selectedCompanion.rawValue,
                    color: .purple
                ) {
                    // Cycle through companions
                    let allCases = CompanionType.allCases
                    if let index = allCases.firstIndex(of: selectedCompanion) {
                        let nextIndex = (index + 1) % allCases.count
                        selectedCompanion = allCases[nextIndex]
                    }
                }
                
                // Time of Day
                ContextChip(
                    icon: selectedTimeOfDay.icon,
                    title: selectedTimeOfDay.rawValue,
                    color: .orange
                ) {
                    let allCases = TimeOfDay.allCases
                    if let index = allCases.firstIndex(of: selectedTimeOfDay) {
                        let nextIndex = (index + 1) % allCases.count
                        selectedTimeOfDay = allCases[nextIndex]
                    }
                }
            }
        }
    }
    
    // MARK: - Weather Summary
    private func weatherSummaryCard(_ weather: WeatherData) -> some View {
        HStack(spacing: 16) {
            // Weather Icon
            Image(systemName: weather.condition.icon)
                .font(.system(size: 36))
                .foregroundColor(weather.condition.color)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(weather.temperatureString)
                    .font(DesignSystem.Typography.title2)
                
                Text(weather.feelsLikeString)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(weather.condition.rawValue)
                    .font(DesignSystem.Typography.callout)
                
                Text(weather.location)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Generate Button
    private var generateButton: some View {
        Button {
            generateOutfits()
        } label: {
            HStack {
                if isGenerating {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "sparkles")
                }
                
                Text(isGenerating ? "Generating..." : "Generate Outfit")
            }
            .font(DesignSystem.Typography.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [Color.accentColor, Color.purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
        }
        .buttonStyle(BounceButtonStyle())
        .disabled(isGenerating || wardrobeManager.items.isEmpty)
    }
    
    // MARK: - Recommendations Section
    private var recommendationsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Recommended Outfits")
                .font(DesignSystem.Typography.title3)
            
            ForEach(outfitGenerator.recommendations) { recommendation in
                NavigationLink {
                    OutfitPreviewView(recommendation: recommendation)
                } label: {
                    OutfitCard(recommendation: recommendation)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "sparkles")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            
            Text("Ready to style you")
                .font(DesignSystem.Typography.title3)
            
            Text("Select your context and tap Generate to get personalized outfit recommendations")
                .font(DesignSystem.Typography.callout)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if wardrobeManager.items.isEmpty {
                VStack(spacing: 8) {
                    Text("Your wardrobe is empty")
                        .font(DesignSystem.Typography.callout)
                        .foregroundColor(.orange)
                    
                    Text("Add some items first to get recommendations")
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
    
    // MARK: - Generate
    private func generateOutfits() {
        isGenerating = true
        
        let context = SceneContext(
            weather: weatherService.currentWeather,
            occasion: selectedOccasion,
            companion: selectedCompanion,
            timeOfDay: selectedTimeOfDay
        )
        
        Task {
            _ = await outfitGenerator.generateRecommendations(
                context: context,
                wardrobe: wardrobeManager.items,
                count: 3
            )
            
            await MainActor.run {
                isGenerating = false
            }
        }
    }
}

// MARK: - Occasion Pill
struct OccasionPill: View {
    let occasion: Occasion
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: occasion.icon)
                    .font(.system(size: 14))
                
                Text(occasion.rawValue)
                    .font(DesignSystem.Typography.callout)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Context Chip
struct ContextChip: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                Text(title)
                    .font(DesignSystem.Typography.callout)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Context Editor Sheet
struct ContextEditorSheet: View {
    @Environment(\.dismiss) var dismiss
    
    @Binding var occasion: Occasion
    @Binding var companion: CompanionType
    @Binding var timeOfDay: TimeOfDay
    
    @State private var activityLevel: ActivityLevel = .moderate
    @State private var indoorOutdoor: IndoorOutdoor = .mixed
    @State private var duration: Duration = .halfDay
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Occasion") {
                    Picker("Occasion", selection: $occasion) {
                        ForEach(Occasion.allCases) { occ in
                            Label(occ.rawValue, systemImage: occ.icon).tag(occ)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Text(occasion.description)
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                }
                
                Section("Who are you meeting?") {
                    Picker("Companion", selection: $companion) {
                        ForEach(CompanionType.allCases) { comp in
                            Label(comp.rawValue, systemImage: comp.icon).tag(comp)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    Text(companion.dressCodeAdvice)
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                }
                
                Section("Time & Activity") {
                    Picker("Time of Day", selection: $timeOfDay) {
                        ForEach(TimeOfDay.allCases, id: \.self) { time in
                            Label(time.rawValue, systemImage: time.icon).tag(time)
                        }
                    }
                    
                    Picker("Activity Level", selection: $activityLevel) {
                        ForEach(ActivityLevel.allCases, id: \.self) { level in
                            Label(level.rawValue, systemImage: level.icon).tag(level)
                        }
                    }
                    
                    Picker("Duration", selection: $duration) {
                        ForEach(Duration.allCases, id: \.self) { dur in
                            Text(dur.rawValue).tag(dur)
                        }
                    }
                }
                
                Section("Environment") {
                    Picker("Indoor/Outdoor", selection: $indoorOutdoor) {
                        ForEach(IndoorOutdoor.allCases, id: \.self) { env in
                            Label(env.rawValue, systemImage: env.icon).tag(env)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Customize Context")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    RecommendationView()
        .environmentObject(WardrobeManager())
        .environmentObject(WeatherService())
        .environmentObject(LocationManager.preview)
        .environmentObject(AIService())
}
