import SwiftUI

struct ClothingCard: View {
    let item: ClothingItem
    var style: CardStyle = .standard
    
    enum CardStyle {
        case standard
        case compact
        case large
    }
    
    var body: some View {
        switch style {
        case .standard:
            standardCard
        case .compact:
            compactCard
        case .large:
            largeCard
        }
    }
    
    // MARK: - Standard Card
    private var standardCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .topTrailing) {
                if let image = item.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color(.tertiarySystemFill))
                        .frame(height: 180)
                        .overlay {
                            Image(systemName: item.category.icon)
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)
                        }
                }
                
                // Favorite Badge
                if item.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.white)
                        .padding(6)
                        .background(Color.pink)
                        .clipShape(Circle())
                        .padding(8)
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(DesignSystem.Typography.callout)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                HStack(spacing: 4) {
                    Image(systemName: item.category.icon)
                        .font(.caption2)
                        .foregroundColor(item.category.color)
                    
                    Text(item.subcategory?.rawValue ?? item.category.rawValue)
                        .font(DesignSystem.Typography.caption2)
                        .foregroundColor(.secondary)
                }
                
                // Color dots
                HStack(spacing: 4) {
                    ForEach(item.colors.prefix(4), id: \.self) { color in
                        Circle()
                            .fill(color.uiColor)
                            .frame(width: 12, height: 12)
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 0.5)
                            }
                    }
                    
                    if item.colors.count > 4 {
                        Text("+\(item.colors.count - 4)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(12)
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
    
    // MARK: - Compact Card
    private var compactCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .topTrailing) {
                if let image = item.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color(.tertiarySystemFill))
                        .frame(width: 120, height: 120)
                        .overlay {
                            Image(systemName: item.category.icon)
                                .font(.title2)
                                .foregroundColor(.secondary)
                        }
                }
                
                if item.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 10))
                        .foregroundColor(.pink)
                        .padding(4)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                        .padding(4)
                }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(DesignSystem.Typography.caption1)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(item.category.rawValue)
                    .font(DesignSystem.Typography.caption2)
                    .foregroundColor(.secondary)
            }
            .padding(8)
        }
        .frame(width: 120)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Large Card
    private var largeCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image
            ZStack(alignment: .bottomLeading) {
                if let image = item.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 280)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color(.tertiarySystemFill))
                        .frame(height: 280)
                        .overlay {
                            Image(systemName: item.category.icon)
                                .font(.system(size: 60))
                                .foregroundColor(.secondary)
                        }
                }
                
                // Gradient overlay
                LinearGradient(
                    colors: [.clear, .black.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 100)
                .frame(maxHeight: .infinity, alignment: .bottom)
                
                // Category badge
                HStack {
                    Image(systemName: item.category.icon)
                        .font(.caption)
                    Text(item.category.rawValue)
                        .font(DesignSystem.Typography.caption1)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .padding(12)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(item.name)
                        .font(DesignSystem.Typography.headline)
                    
                    Spacer()
                    
                    if item.isFavorite {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.pink)
                    }
                }
                
                if let brand = item.brand {
                    Text(brand)
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                }
                
                // Colors and styles
                HStack {
                    // Colors
                    HStack(spacing: 4) {
                        ForEach(item.colors.prefix(3), id: \.self) { color in
                            Circle()
                                .fill(color.uiColor)
                                .frame(width: 16, height: 16)
                                .overlay {
                                    Circle()
                                        .strokeBorder(Color.gray.opacity(0.3), lineWidth: 0.5)
                                }
                        }
                    }
                    
                    Spacer()
                    
                    // Warmth
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { level in
                            Image(systemName: level <= item.warmthLevel.rawValue ? "flame.fill" : "flame")
                                .font(.caption2)
                                .foregroundColor(level <= item.warmthLevel.rawValue ? .orange : .gray.opacity(0.3))
                        }
                    }
                }
                
                // Stats
                HStack(spacing: 16) {
                    Label("\(item.wearCount) wears", systemImage: "figure.walk")
                    
                    if let lastWorn = item.lastWorn {
                        Label(lastWorn.relativeString, systemImage: "clock")
                    }
                }
                .font(DesignSystem.Typography.caption2)
                .foregroundColor(.secondary)
            }
            .padding(16)
        }
        .background(Color(.secondarySystemBackground))
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            // Standard cards
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(ClothingItem.sampleItems) { item in
                    ClothingCard(item: item, style: .standard)
                }
            }
            
            // Compact cards
            ScrollView(.horizontal) {
                HStack(spacing: 12) {
                    ForEach(ClothingItem.sampleItems) { item in
                        ClothingCard(item: item, style: .compact)
                    }
                }
            }
            
            // Large card
            ClothingCard(item: ClothingItem.sampleItems[0], style: .large)
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
