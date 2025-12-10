import SwiftUI

struct WardrobeView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @Binding var showCamera: Bool
    
    @State private var searchText = ""
    @State private var selectedCategory: ClothingCategory?
    @State private var sortOption: SortOption = .dateAdded
    @State private var showFilters = false
    @State private var viewMode: ViewMode = .grid
    
    enum SortOption: String, CaseIterable {
        case dateAdded = "Date Added"
        case name = "Name"
        case category = "Category"
        case wearCount = "Most Worn"
        case lastWorn = "Recently Worn"
    }
    
    enum ViewMode {
        case grid
        case list
    }
    
    var filteredItems: [ClothingItem] {
        var items = wardrobeManager.items
        
        // Filter by category
        if let category = selectedCategory {
            items = items.filter { $0.category == category }
        }
        
        // Filter by search
        if !searchText.isEmpty {
            items = wardrobeManager.items(matching: searchText)
            if let category = selectedCategory {
                items = items.filter { $0.category == category }
            }
        }
        
        // Sort
        switch sortOption {
        case .dateAdded:
            items.sort { $0.dateAdded > $1.dateAdded }
        case .name:
            items.sort { $0.name < $1.name }
        case .category:
            items.sort { $0.category.rawValue < $1.category.rawValue }
        case .wearCount:
            items.sort { $0.wearCount > $1.wearCount }
        case .lastWorn:
            items.sort { ($0.lastWorn ?? .distantPast) > ($1.lastWorn ?? .distantPast) }
        }
        
        return items
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Category Picker
                categoryScrollView
                
                // Items Grid/List
                if filteredItems.isEmpty {
                    emptyStateView
                } else {
                    itemsView
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Wardrobe")
            .searchable(text: $searchText, prompt: "Search items...")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        // View Mode Toggle
                        Button {
                            withAnimation {
                                viewMode = viewMode == .grid ? .list : .grid
                            }
                        } label: {
                            Image(systemName: viewMode == .grid ? "list.bullet" : "square.grid.2x2")
                        }
                        
                        // Sort Menu
                        Menu {
                            ForEach(SortOption.allCases, id: \.self) { option in
                                Button {
                                    sortOption = option
                                } label: {
                                    HStack {
                                        Text(option.rawValue)
                                        if sortOption == option {
                                            Image(systemName: "checkmark")
                                        }
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }
                        
                        // Add Button
                        Button {
                            showCamera = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Category Scroll View
    private var categoryScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // All Items
                CategoryChip(
                    title: "All",
                    icon: "square.grid.2x2",
                    isSelected: selectedCategory == nil,
                    count: wardrobeManager.items.count
                ) {
                    withAnimation { selectedCategory = nil }
                }
                
                // Categories
                ForEach(ClothingCategory.allCases) { category in
                    let count = wardrobeManager.items(for: category).count
                    if count > 0 {
                        CategoryChip(
                            title: category.rawValue,
                            icon: category.icon,
                            isSelected: selectedCategory == category,
                            count: count,
                            color: category.color
                        ) {
                            withAnimation {
                                selectedCategory = selectedCategory == category ? nil : category
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(Color(.systemBackground))
    }
    
    // MARK: - Items View
    @ViewBuilder
    private var itemsView: some View {
        if viewMode == .grid {
            gridView
        } else {
            listView
        }
    }
    
    private var gridView: some View {
        ScrollView {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(filteredItems) { item in
                    NavigationLink {
                        ClothingDetailView(item: item)
                    } label: {
                        ClothingCard(item: item, style: .standard)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        itemContextMenu(for: item)
                    }
                }
            }
            .padding()
        }
    }
    
    private var listView: some View {
        List {
            ForEach(filteredItems) { item in
                NavigationLink {
                    ClothingDetailView(item: item)
                } label: {
                    ClothingListRow(item: item)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button(role: .destructive) {
                        wardrobeManager.deleteItem(item)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                    
                    Button {
                        wardrobeManager.toggleFavorite(item)
                    } label: {
                        Label(
                            item.isFavorite ? "Unfavorite" : "Favorite",
                            systemImage: item.isFavorite ? "heart.slash" : "heart"
                        )
                    }
                    .tint(.pink)
                }
            }
        }
        .listStyle(.plain)
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "hanger")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text(searchText.isEmpty ? "Your wardrobe is empty" : "No items found")
                .font(DesignSystem.Typography.title3)
                .foregroundColor(.primary)
            
            Text(searchText.isEmpty ? "Add your first item by tapping the + button" : "Try adjusting your search or filters")
                .font(DesignSystem.Typography.callout)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            if searchText.isEmpty {
                Button {
                    showCamera = true
                } label: {
                    Label("Add Item", systemImage: "plus")
                        .font(DesignSystem.Typography.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .cornerRadius(25)
                }
                .padding(.top, 8)
            }
            
            Spacer()
        }
    }
    
    // MARK: - Context Menu
    @ViewBuilder
    private func itemContextMenu(for item: ClothingItem) -> some View {
        Button {
            wardrobeManager.toggleFavorite(item)
        } label: {
            Label(
                item.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                systemImage: item.isFavorite ? "heart.slash" : "heart"
            )
        }
        
        Button {
            wardrobeManager.markAsWorn(item)
        } label: {
            Label("Mark as Worn", systemImage: "checkmark.circle")
        }
        
        Divider()
        
        Button(role: .destructive) {
            wardrobeManager.deleteItem(item)
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let count: Int
    var color: Color = .accentColor
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                
                Text(title)
                    .font(DesignSystem.Typography.callout)
                
                Text("\(count)")
                    .font(DesignSystem.Typography.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(isSelected ? Color.white.opacity(0.3) : Color(.tertiarySystemFill))
                    )
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? color : Color(.secondarySystemBackground))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Clothing List Row
struct ClothingListRow: View {
    let item: ClothingItem
    
    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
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
                            .foregroundColor(.secondary)
                    }
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.name)
                        .font(DesignSystem.Typography.headline)
                    
                    if item.isFavorite {
                        Image(systemName: "heart.fill")
                            .font(.caption)
                            .foregroundColor(.pink)
                    }
                }
                
                Text(item.subcategory?.rawValue ?? item.category.rawValue)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 4) {
                    ForEach(item.colors.prefix(3), id: \.self) { color in
                        Circle()
                            .fill(color.uiColor)
                            .frame(width: 12, height: 12)
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 0.5)
                            }
                    }
                }
            }
            
            Spacer()
            
            // Wear count
            if item.wearCount > 0 {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(item.wearCount)")
                        .font(DesignSystem.Typography.headline)
                        .foregroundColor(.secondary)
                    Text("wears")
                        .font(DesignSystem.Typography.caption2)
                        .foregroundColor(.tertiaryLabel)
                }
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    WardrobeView(showCamera: .constant(false))
        .environmentObject(WardrobeManager())
}
