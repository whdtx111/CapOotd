import SwiftUI

struct OutfitCard: View {
    let recommendation: OutfitRecommendation
    var style: CardStyle = .standard
    
    enum CardStyle {
        case standard
        case compact
        case featured
    }
    
    var body: some View {
        switch style {
        case .standard:
            standardCard
        case .compact:
            compactCard
        case .featured:
            featuredCard
        }
    }
    
    // MARK: - Standard Card
    private var standardCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Items Preview
            HStack(spacing: 8) {
                ForEach(recommendation.clothingItems.prefix(4)) { item in
                    itemThumbnail(item)
                }
                
                if recommendation.clothingItems.count > 4 {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color(.tertiarySystemFill))
                        
                        Text("+\(recommendation.clothingItems.count - 4)")
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.secondary)
                    }
                    .frame(width: 60, height: 60)
                }
            }
            
            // Info
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(recommendation.outfit.name)
                        .font(DesignSystem.Typography.headline)
                    
                    HStack(spacing: 8) {
                        Label(recommendation.outfit.occasion.rawValue, systemImage: recommendation.outfit.occasion.icon)
                            .font(DesignSystem.Typography.caption2)
                            .foregroundColor(.secondary)
                        
                        Text("•")
                            .foregroundColor(.secondary)
                        
                        Text("\(recommendation.clothingItems.count) items")
                            .font(DesignSystem.Typography.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Score Badge
                ZStack {
                    Circle()
                        .fill(recommendation.scoreColor.opacity(0.15))
                        .frame(width: 50, height: 50)
                    
                    VStack(spacing: 0) {
                        Text("\(Int(recommendation.matchScore))")
                            .font(DesignSystem.Typography.headline)
                            .foregroundColor(recommendation.scoreColor)
                        
                        Text("%")
                            .font(DesignSystem.Typography.caption2)
                            .foregroundColor(recommendation.scoreColor)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(20)
    }
    
    // MARK: - Compact Card
    private var compactCard: some View {
        HStack(spacing: 12) {
            // Stacked thumbnails
            ZStack {
                ForEach(Array(recommendation.clothingItems.prefix(3).enumerated()), id: \.element.id) { index, item in
                    if let image = item.image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 50, height: 50)
                            .cornerRadius(8)
                            .offset(x: CGFloat(index * 10))
                    }
                }
            }
            .frame(width: 70)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(recommendation.outfit.name)
                    .font(DesignSystem.Typography.callout)
                    .fontWeight(.medium)
                
                Text("\(recommendation.clothingItems.count) items")
                    .font(DesignSystem.Typography.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Score
            Text("\(Int(recommendation.matchScore))%")
                .font(DesignSystem.Typography.callout)
                .fontWeight(.semibold)
                .foregroundColor(recommendation.scoreColor)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Featured Card
    private var featuredCard: some View {
        VStack(spacing: 0) {
            // Large Preview
            ZStack(alignment: .bottomLeading) {
                // Items grid
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 4
                ) {
                    ForEach(recommendation.clothingItems.prefix(4)) { item in
                        if let image = item.image {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 120)
                                .clipped()
                        } else {
                            Rectangle()
                                .fill(Color(.tertiarySystemFill))
                                .frame(height: 120)
                                .overlay {
                                    Image(systemName: item.category.icon)
                                        .foregroundColor(.secondary)
                                }
                        }
                    }
                }
                
                // Gradient overlay
                LinearGradient(
                    colors: [.clear, .black.opacity(0.7)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 80)
                
                // Score badge
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(recommendation.scoreGrade)
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Text("\(Int(recommendation.matchScore))% Match")
                            .font(DesignSystem.Typography.headline)
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                }
                .padding()
            }
            .frame(height: 250)
            .clipped()
            
            // Info Section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(recommendation.outfit.name)
                        .font(DesignSystem.Typography.title3)
                    
                    Spacer()
                    
                    // Occasion badge
                    HStack(spacing: 4) {
                        Image(systemName: recommendation.outfit.occasion.icon)
                        Text(recommendation.outfit.occasion.rawValue)
                    }
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.accentColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.accentColor.opacity(0.1))
                    .cornerRadius(20)
                }
                
                // Reasons
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(recommendation.reasons.prefix(2), id: \.self) { reason in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.green)
                            
                            Text(reason)
                                .font(DesignSystem.Typography.caption1)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                
                // Score bars
                HStack(spacing: 8) {
                    MiniScoreBar(label: "Weather", value: recommendation.weatherSuitability, color: .blue)
                    MiniScoreBar(label: "Style", value: recommendation.styleSuitability, color: .purple)
                    MiniScoreBar(label: "Occasion", value: recommendation.occasionSuitability, color: .orange)
                }
            }
            .padding()
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(24)
        .shadow(color: .black.opacity(0.1), radius: 15, y: 8)
    }
    
    // MARK: - Item Thumbnail
    private func itemThumbnail(_ item: ClothingItem) -> some View {
        Group {
            if let image = item.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.tertiarySystemFill))
                    .frame(width: 60, height: 60)
                    .overlay {
                        Image(systemName: item.category.icon)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
            }
        }
    }
}

// MARK: - Mini Score Bar
struct MiniScoreBar: View {
    let label: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.tertiarySystemFill))
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: geometry.size.width * value / 100)
                }
            }
            .frame(height: 4)
            
            Text(label)
                .font(.system(size: 9))
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            OutfitCard(
                recommendation: OutfitRecommendation(
                    outfit: Outfit(name: "Casual Friday", items: []),
                    clothingItems: ClothingItem.sampleItems,
                    matchScore: 85,
                    reasons: ["Perfect for mild weather", "Casual style matches the occasion"],
                    weatherSuitability: 90,
                    styleSuitability: 85,
                    occasionSuitability: 80
                ),
                style: .standard
            )
            
            OutfitCard(
                recommendation: OutfitRecommendation(
                    outfit: Outfit(name: "Date Night", items: []),
                    clothingItems: ClothingItem.sampleItems,
                    matchScore: 92,
                    reasons: ["Elegant and romantic", "Great for evening"],
                    weatherSuitability: 85,
                    styleSuitability: 95,
                    occasionSuitability: 90
                ),
                style: .compact
            )
            
            OutfitCard(
                recommendation: OutfitRecommendation(
                    outfit: Outfit(name: "Weekend Brunch", items: []),
                    clothingItems: ClothingItem.sampleItems,
                    matchScore: 88,
                    reasons: ["Relaxed and stylish", "Weather appropriate"],
                    weatherSuitability: 88,
                    styleSuitability: 90,
                    occasionSuitability: 85
                ),
                style: .featured
            )
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
