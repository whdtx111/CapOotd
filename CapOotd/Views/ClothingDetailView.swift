import SwiftUI

struct ClothingDetailView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @Environment(\.dismiss) var dismiss
    
    let item: ClothingItem
    
    @State private var isEditing = false
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Image
                imageSection
                
                // Info Cards
                VStack(spacing: 16) {
                    // Basic Info
                    basicInfoCard
                    
                    // Colors
                    colorsCard
                    
                    // Style & Season
                    styleSeasonCard
                    
                    // Stats
                    statsCard
                    
                    // Notes
                    if let notes = item.notes, !notes.isEmpty {
                        notesCard(notes)
                    }
                }
                .padding(.horizontal)
                
                // Action Buttons
                actionButtons
                    .padding(.horizontal)
                    .padding(.bottom, 24)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(item.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        isEditing = true
                    } label: {
                        Label("Edit", systemImage: "pencil")
                    }
                    
                    Button {
                        wardrobeManager.toggleFavorite(item)
                    } label: {
                        Label(
                            item.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                            systemImage: item.isFavorite ? "heart.slash" : "heart"
                        )
                    }
                    
                    Divider()
                    
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $isEditing) {
            EditItemView(item: item)
        }
        .alert("Delete Item", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                wardrobeManager.deleteItem(item)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete \"\(item.name)\"? This action cannot be undone.")
        }
    }
    
    // MARK: - Image Section
    private var imageSection: some View {
        ZStack(alignment: .topTrailing) {
            if let image = item.image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 400)
            } else {
                RoundedRectangle(cornerRadius: 0)
                    .fill(Color(.secondarySystemBackground))
                    .frame(height: 300)
                    .overlay {
                        Image(systemName: item.category.icon)
                            .font(.system(size: 80))
                            .foregroundColor(.secondary)
                    }
            }
            
            // Favorite Badge
            if item.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundColor(.pink)
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
                    .padding()
            }
        }
    }
    
    // MARK: - Basic Info Card
    private var basicInfoCard: some View {
        VStack(spacing: 16) {
            HStack {
                // Category Icon
                Circle()
                    .fill(item.category.color.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay {
                        Image(systemName: item.category.icon)
                            .font(.title3)
                            .foregroundColor(item.category.color)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.category.rawValue)
                        .font(DesignSystem.Typography.headline)
                    
                    if let subcategory = item.subcategory {
                        Text(subcategory.rawValue)
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                // Warmth Level
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Warmth")
                        .font(DesignSystem.Typography.caption2)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { level in
                            Circle()
                                .fill(level <= item.warmthLevel.rawValue ? Color.orange : Color(.tertiarySystemFill))
                                .frame(width: 8, height: 8)
                        }
                    }
                }
            }
            
            if let brand = item.brand {
                HStack {
                    Text("Brand")
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(brand)
                        .font(DesignSystem.Typography.callout)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Colors Card
    private var colorsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Colors")
                .font(DesignSystem.Typography.headline)
            
            HStack(spacing: 12) {
                ForEach(item.colors, id: \.self) { color in
                    VStack(spacing: 6) {
                        Circle()
                            .fill(color.uiColor)
                            .frame(width: 40, height: 40)
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 1)
                            }
                        
                        Text(color.rawValue)
                            .font(DesignSystem.Typography.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Style & Season Card
    private var styleSeasonCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Styles
            VStack(alignment: .leading, spacing: 8) {
                Text("Styles")
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
                
                FlowLayout(spacing: 8) {
                    ForEach(item.styles, id: \.self) { style in
                        Text(style.rawValue)
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color(.tertiarySystemFill))
                            .cornerRadius(16)
                    }
                }
            }
            
            Divider()
            
            // Seasons
            VStack(alignment: .leading, spacing: 8) {
                Text("Seasons")
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 8) {
                    ForEach(item.seasons, id: \.self) { season in
                        Text(season.rawValue)
                            .font(DesignSystem.Typography.caption1)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(seasonColor(season))
                            .cornerRadius(16)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Stats Card
    private var statsCard: some View {
        HStack(spacing: 0) {
            StatItem(title: "Worn", value: "\(item.wearCount)", icon: "figure.walk")
            
            Divider()
                .frame(height: 40)
            
            StatItem(
                title: "Last Worn",
                value: item.lastWorn?.relativeString ?? "Never",
                icon: "calendar"
            )
            
            Divider()
                .frame(height: 40)
            
            StatItem(
                title: "Added",
                value: item.dateAdded.relativeString,
                icon: "plus.circle"
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Notes Card
    private func notesCard(_ notes: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Notes")
                .font(DesignSystem.Typography.headline)
            
            Text(notes)
                .font(DesignSystem.Typography.callout)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                wardrobeManager.markAsWorn(item)
                HapticFeedback.success.trigger()
            } label: {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Wore Today")
                }
                .font(DesignSystem.Typography.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.accentColor)
                .cornerRadius(16)
            }
            .buttonStyle(BounceButtonStyle())
            
            Button {
                wardrobeManager.toggleFavorite(item)
                HapticFeedback.light.trigger()
            } label: {
                Image(systemName: item.isFavorite ? "heart.fill" : "heart")
                    .font(.title2)
                    .foregroundColor(item.isFavorite ? .pink : .primary)
                    .frame(width: 56, height: 56)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(16)
            }
            .buttonStyle(BounceButtonStyle())
        }
    }
    
    // MARK: - Helpers
    private func seasonColor(_ season: SeasonSuitability) -> Color {
        switch season {
        case .spring: return .green
        case .summer: return .orange
        case .autumn: return .brown
        case .winter: return .blue
        case .allSeason: return .purple
        }
    }
}

// MARK: - Stat Item
struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
            
            Text(value)
                .font(DesignSystem.Typography.callout)
                .fontWeight(.semibold)
            
            Text(title)
                .font(DesignSystem.Typography.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Edit Item View
struct EditItemView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @Environment(\.dismiss) var dismiss
    
    let item: ClothingItem
    
    @State private var name: String
    @State private var category: ClothingCategory
    @State private var selectedColors: Set<ClothingColor>
    @State private var selectedStyles: Set<ClothingStyle>
    @State private var selectedSeasons: Set<SeasonSuitability>
    @State private var warmthLevel: WarmthLevel
    @State private var brand: String
    @State private var notes: String
    
    init(item: ClothingItem) {
        self.item = item
        _name = State(initialValue: item.name)
        _category = State(initialValue: item.category)
        _selectedColors = State(initialValue: Set(item.colors))
        _selectedStyles = State(initialValue: Set(item.styles))
        _selectedSeasons = State(initialValue: Set(item.seasons))
        _warmthLevel = State(initialValue: item.warmthLevel)
        _brand = State(initialValue: item.brand ?? "")
        _notes = State(initialValue: item.notes ?? "")
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Info") {
                    TextField("Name", text: $name)
                    
                    Picker("Category", selection: $category) {
                        ForEach(ClothingCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                    
                    TextField("Brand", text: $brand)
                }
                
                Section("Colors") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(ClothingColor.allCases, id: \.self) { color in
                                ColorSelectionButton(
                                    color: color,
                                    isSelected: selectedColors.contains(color)
                                ) {
                                    if selectedColors.contains(color) {
                                        selectedColors.remove(color)
                                    } else {
                                        selectedColors.insert(color)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                Section("Style") {
                    FlowLayout(spacing: 8) {
                        ForEach(ClothingStyle.allCases, id: \.self) { style in
                            ToggleChip(
                                title: style.rawValue,
                                isSelected: selectedStyles.contains(style)
                            ) {
                                if selectedStyles.contains(style) {
                                    selectedStyles.remove(style)
                                } else {
                                    selectedStyles.insert(style)
                                }
                            }
                        }
                    }
                }
                
                Section("Warmth & Season") {
                    Picker("Warmth", selection: $warmthLevel) {
                        ForEach(WarmthLevel.allCases, id: \.self) { level in
                            Text(level.description).tag(level)
                        }
                    }
                    
                    FlowLayout(spacing: 8) {
                        ForEach(SeasonSuitability.allCases, id: \.self) { season in
                            ToggleChip(
                                title: season.rawValue,
                                isSelected: selectedSeasons.contains(season)
                            ) {
                                if selectedSeasons.contains(season) {
                                    selectedSeasons.remove(season)
                                } else {
                                    selectedSeasons.insert(season)
                                }
                            }
                        }
                    }
                }
                
                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
    }
    
    private func saveChanges() {
        var updatedItem = item
        updatedItem.name = name
        updatedItem.category = category
        updatedItem.colors = Array(selectedColors)
        updatedItem.styles = Array(selectedStyles)
        updatedItem.seasons = Array(selectedSeasons)
        updatedItem.warmthLevel = warmthLevel
        updatedItem.brand = brand.isEmpty ? nil : brand
        updatedItem.notes = notes.isEmpty ? nil : notes
        
        wardrobeManager.updateItem(updatedItem)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        ClothingDetailView(item: ClothingItem.sampleItems[0])
            .environmentObject(WardrobeManager())
    }
}
