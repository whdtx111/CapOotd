import SwiftUI

struct OutfitPreviewView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @Environment(\.dismiss) var dismiss
    
    let recommendation: OutfitRecommendation
    
    @State private var previewImage: UIImage?
    @State private var isGeneratingPreview = false
    @State private var showShareSheet = false
    @State private var isSaved = false
    
    @StateObject private var outfitGenerator = OutfitGenerator()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Preview Image
                previewSection
                
                // Score Section
                scoreSection
                
                // Items Section
                itemsSection
                
                // Reasons Section
                reasonsSection
                
                // Action Buttons
                actionButtons
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Outfit Preview")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(previewImage == nil)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let image = previewImage {
                ShareSheet(items: [image])
            }
        }
        .onAppear {
            generatePreview()
        }
    }
    
    // MARK: - Preview Section
    private var previewSection: some View {
        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.secondarySystemBackground))
                    .aspectRatio(3/4, contentMode: .fit)
                
                if isGeneratingPreview {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Generating preview...")
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.secondary)
                    }
                } else if let image = previewImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(20)
                        .padding(8)
                } else {
                    // Fallback grid of items
                    itemsGridPreview
                }
            }
            .frame(maxHeight: 450)
            
            // Outfit name
            Text(recommendation.outfit.name)
                .font(DesignSystem.Typography.title2)
        }
    }
    
    // MARK: - Items Grid Preview
    private var itemsGridPreview: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 8
        ) {
            ForEach(recommendation.clothingItems.prefix(4)) { item in
                if let image = item.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 150)
                        .clipped()
                        .cornerRadius(12)
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.tertiarySystemFill))
                        .frame(height: 150)
                        .overlay {
                            Image(systemName: item.category.icon)
                                .font(.title)
                                .foregroundColor(.secondary)
                        }
                }
            }
        }
        .padding()
    }
    
    // MARK: - Score Section
    private var scoreSection: some View {
        VStack(spacing: 16) {
            // Overall Score
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Match Score")
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                    
                    Text(recommendation.scoreGrade)
                        .font(DesignSystem.Typography.headline)
                        .foregroundColor(recommendation.scoreColor)
                }
                
                Spacer()
                
                // Score Circle
                ZStack {
                    Circle()
                        .stroke(Color(.tertiarySystemFill), lineWidth: 8)
                    
                    Circle()
                        .trim(from: 0, to: recommendation.matchScore / 100)
                        .stroke(recommendation.scoreColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    
                    Text("\(Int(recommendation.matchScore))")
                        .font(DesignSystem.Typography.title2)
                        .foregroundColor(recommendation.scoreColor)
                }
                .frame(width: 70, height: 70)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(16)
            
            // Detailed Scores
            HStack(spacing: 12) {
                ScoreBar(title: "Weather", score: recommendation.weatherSuitability, color: .blue)
                ScoreBar(title: "Style", score: recommendation.styleSuitability, color: .purple)
                ScoreBar(title: "Occasion", score: recommendation.occasionSuitability, color: .orange)
            }
        }
    }
    
    // MARK: - Items Section
    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Items in this outfit")
                .font(DesignSystem.Typography.headline)
            
            ForEach(recommendation.clothingItems) { item in
                NavigationLink {
                    ClothingDetailView(item: item)
                } label: {
                    HStack(spacing: 12) {
                        // Thumbnail
                        if let image = item.image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .cornerRadius(10)
                        } else {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(.tertiarySystemFill))
                                .frame(width: 60, height: 60)
                                .overlay {
                                    Image(systemName: item.category.icon)
                                        .foregroundColor(.secondary)
                                }
                        }
                        
                        // Info
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.name)
                                .font(DesignSystem.Typography.callout)
                                .foregroundColor(.primary)
                            
                            Text(item.category.rawValue)
                                .font(DesignSystem.Typography.caption1)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Reasons Section
    private var reasonsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Why this outfit?")
                .font(DesignSystem.Typography.headline)
            
            ForEach(recommendation.reasons, id: \.self) { reason in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    
                    Text(reason)
                        .font(DesignSystem.Typography.callout)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Wear This
            Button {
                wearOutfit()
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Wear This Outfit")
                }
                .font(DesignSystem.Typography.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .cornerRadius(16)
            }
            .buttonStyle(BounceButtonStyle())
            
            HStack(spacing: 12) {
                // Save Outfit
                Button {
                    saveOutfit()
                } label: {
                    HStack {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        Text(isSaved ? "Saved" : "Save")
                    }
                    .font(DesignSystem.Typography.callout)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
                
                // Regenerate
                Button {
                    // Regenerate would go here
                } label: {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("New Outfit")
                    }
                    .font(DesignSystem.Typography.callout)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
            }
        }
    }
    
    // MARK: - Actions
    private func generatePreview() {
        isGeneratingPreview = true
        
        Task {
            let image = await outfitGenerator.generatePreviewImage(for: recommendation)
            await MainActor.run {
                previewImage = image
                isGeneratingPreview = false
            }
        }
    }
    
    private func wearOutfit() {
        wardrobeManager.markOutfitAsWorn(recommendation.outfit)
        HapticFeedback.success.trigger()
        dismiss()
    }
    
    private func saveOutfit() {
        if !isSaved {
            wardrobeManager.addOutfit(recommendation.outfit)
            isSaved = true
            HapticFeedback.success.trigger()
        }
    }
}

// MARK: - Score Bar
struct ScoreBar: View {
    let title: String
    let score: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(DesignSystem.Typography.caption2)
                .foregroundColor(.secondary)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(.tertiarySystemFill))
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * score / 100)
                }
            }
            .frame(height: 8)
            
            Text("\(Int(score))%")
                .font(DesignSystem.Typography.caption2)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    NavigationStack {
        OutfitPreviewView(
            recommendation: OutfitRecommendation(
                outfit: Outfit(name: "Casual Friday", items: []),
                clothingItems: ClothingItem.sampleItems,
                matchScore: 85,
                reasons: [
                    "Perfect for mild weather",
                    "Casual style matches the occasion",
                    "Colors complement each other"
                ],
                weatherSuitability: 90,
                styleSuitability: 85,
                occasionSuitability: 80
            )
        )
        .environmentObject(WardrobeManager())
    }
}
