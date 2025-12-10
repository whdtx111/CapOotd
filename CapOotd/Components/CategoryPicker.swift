import SwiftUI

struct CategoryPicker: View {
    @Binding var selectedCategory: ClothingCategory?
    var showAll: Bool = true
    var style: PickerStyle = .scroll
    
    enum PickerStyle {
        case scroll
        case grid
        case list
    }
    
    var body: some View {
        switch style {
        case .scroll:
            scrollPicker
        case .grid:
            gridPicker
        case .list:
            listPicker
        }
    }
    
    // MARK: - Scroll Picker
    private var scrollPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                if showAll {
                    CategoryButton(
                        icon: "square.grid.2x2",
                        title: "All",
                        color: .accentColor,
                        isSelected: selectedCategory == nil
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedCategory = nil
                        }
                    }
                }
                
                ForEach(ClothingCategory.allCases) { category in
                    CategoryButton(
                        icon: category.icon,
                        title: category.rawValue,
                        color: category.color,
                        isSelected: selectedCategory == category
                    ) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            selectedCategory = selectedCategory == category ? nil : category
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Grid Picker
    private var gridPicker: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ],
            spacing: 12
        ) {
            if showAll {
                CategoryGridItem(
                    icon: "square.grid.2x2",
                    title: "All",
                    color: .accentColor,
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
            }
            
            ForEach(ClothingCategory.allCases) { category in
                CategoryGridItem(
                    icon: category.icon,
                    title: category.rawValue,
                    color: category.color,
                    isSelected: selectedCategory == category
                ) {
                    selectedCategory = selectedCategory == category ? nil : category
                }
            }
        }
    }
    
    // MARK: - List Picker
    private var listPicker: some View {
        VStack(spacing: 8) {
            if showAll {
                CategoryListItem(
                    icon: "square.grid.2x2",
                    title: "All Categories",
                    color: .accentColor,
                    isSelected: selectedCategory == nil
                ) {
                    selectedCategory = nil
                }
            }
            
            ForEach(ClothingCategory.allCases) { category in
                CategoryListItem(
                    icon: category.icon,
                    title: category.rawValue,
                    color: category.color,
                    isSelected: selectedCategory == category
                ) {
                    selectedCategory = selectedCategory == category ? nil : category
                }
            }
        }
    }
}

// MARK: - Category Button (Scroll Style)
struct CategoryButton: View {
    let icon: String
    let title: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isSelected ? color : color.opacity(0.15))
                        .frame(width: 56, height: 56)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(isSelected ? .white : color)
                }
                
                Text(title)
                    .font(DesignSystem.Typography.caption2)
                    .foregroundColor(isSelected ? color : .secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category Grid Item
struct CategoryGridItem: View {
    let icon: String
    let title: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isSelected ? color : color.opacity(0.1))
                        .frame(height: 60)
                    
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(isSelected ? .white : color)
                }
                
                Text(title)
                    .font(DesignSystem.Typography.caption2)
                    .foregroundColor(isSelected ? color : .primary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category List Item
struct CategoryListItem: View {
    let icon: String
    let title: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(color)
                }
                
                Text(title)
                    .font(DesignSystem.Typography.callout)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.callout.bold())
                        .foregroundColor(color)
                }
            }
            .padding()
            .background(isSelected ? color.opacity(0.1) : Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var selected: ClothingCategory?
        
        var body: some View {
            ScrollView {
                VStack(spacing: 32) {
                    VStack(alignment: .leading) {
                        Text("Scroll Style")
                            .font(.headline)
                        CategoryPicker(selectedCategory: $selected, style: .scroll)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("Grid Style")
                            .font(.headline)
                        CategoryPicker(selectedCategory: $selected, style: .grid)
                            .padding(.horizontal)
                    }
                    
                    VStack(alignment: .leading) {
                        Text("List Style")
                            .font(.headline)
                        CategoryPicker(selectedCategory: $selected, style: .list)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
        }
    }
    
    return PreviewWrapper()
}
