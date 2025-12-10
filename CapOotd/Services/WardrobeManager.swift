import Foundation
import SwiftUI

// MARK: - Wardrobe Manager
@MainActor
class WardrobeManager: ObservableObject {
    @Published var items: [ClothingItem] = []
    @Published var outfits: [Outfit] = []
    @Published var isLoading = false
    
    private let itemsKey = "wardrobeItems"
    private let outfitsKey = "savedOutfits"
    
    init() {
        loadItems()
        loadOutfits()
    }
    
    // MARK: - Items Management
    func addItem(_ item: ClothingItem) {
        items.append(item)
        saveItems()
    }
    
    func updateItem(_ item: ClothingItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index] = item
            saveItems()
        }
    }
    
    func deleteItem(_ item: ClothingItem) {
        items.removeAll { $0.id == item.id }
        // Also remove from any outfits
        for (index, outfit) in outfits.enumerated() {
            if outfit.items.contains(item.id) {
                outfits[index].items.removeAll { $0 == item.id }
            }
        }
        saveItems()
        saveOutfits()
    }
    
    func toggleFavorite(_ item: ClothingItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isFavorite.toggle()
            saveItems()
        }
    }
    
    func markAsWorn(_ item: ClothingItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].lastWorn = Date()
            items[index].wearCount += 1
            saveItems()
        }
    }
    
    // MARK: - Filtering
    func items(for category: ClothingCategory) -> [ClothingItem] {
        items.filter { $0.category == category }
    }
    
    func items(matching search: String) -> [ClothingItem] {
        guard !search.isEmpty else { return items }
        let lowercasedSearch = search.lowercased()
        return items.filter {
            $0.name.lowercased().contains(lowercasedSearch) ||
            $0.category.rawValue.lowercased().contains(lowercasedSearch) ||
            $0.subcategory?.rawValue.lowercased().contains(lowercasedSearch) == true ||
            $0.brand?.lowercased().contains(lowercasedSearch) == true ||
            $0.tags.contains { $0.lowercased().contains(lowercasedSearch) }
        }
    }
    
    func items(for style: ClothingStyle) -> [ClothingItem] {
        items.filter { $0.styles.contains(style) }
    }
    
    func items(for season: SeasonSuitability) -> [ClothingItem] {
        items.filter { $0.seasons.contains(season) || $0.seasons.contains(.allSeason) }
    }
    
    func items(with color: ClothingColor) -> [ClothingItem] {
        items.filter { $0.colors.contains(color) }
    }
    
    var favoriteItems: [ClothingItem] {
        items.filter(\.isFavorite)
    }
    
    var recentlyWornItems: [ClothingItem] {
        items
            .filter { $0.lastWorn != nil }
            .sorted { ($0.lastWorn ?? .distantPast) > ($1.lastWorn ?? .distantPast) }
    }
    
    var recentlyAddedItems: [ClothingItem] {
        items.sorted { $0.dateAdded > $1.dateAdded }
    }
    
    // MARK: - Statistics
    var categoryStats: [ClothingCategory: Int] {
        Dictionary(grouping: items, by: \.category).mapValues(\.count)
    }
    
    var colorStats: [ClothingColor: Int] {
        var stats: [ClothingColor: Int] = [:]
        for item in items {
            for color in item.colors {
                stats[color, default: 0] += 1
            }
        }
        return stats
    }
    
    var styleStats: [ClothingStyle: Int] {
        var stats: [ClothingStyle: Int] = [:]
        for item in items {
            for style in item.styles {
                stats[style, default: 0] += 1
            }
        }
        return stats
    }
    
    var totalItemCount: Int {
        items.count
    }
    
    var unwornItems: [ClothingItem] {
        items.filter { $0.wearCount == 0 }
    }
    
    // MARK: - Outfits Management
    func addOutfit(_ outfit: Outfit) {
        outfits.append(outfit)
        saveOutfits()
    }
    
    func updateOutfit(_ outfit: Outfit) {
        if let index = outfits.firstIndex(where: { $0.id == outfit.id }) {
            outfits[index] = outfit
            saveOutfits()
        }
    }
    
    func deleteOutfit(_ outfit: Outfit) {
        outfits.removeAll { $0.id == outfit.id }
        saveOutfits()
    }
    
    func toggleOutfitFavorite(_ outfit: Outfit) {
        if let index = outfits.firstIndex(where: { $0.id == outfit.id }) {
            outfits[index].isFavorite.toggle()
            saveOutfits()
        }
    }
    
    func markOutfitAsWorn(_ outfit: Outfit) {
        if let index = outfits.firstIndex(where: { $0.id == outfit.id }) {
            outfits[index].lastWorn = Date()
            saveOutfits()
        }
        
        // Also mark individual items as worn
        for itemId in outfit.items {
            if let item = items.first(where: { $0.id == itemId }) {
                markAsWorn(item)
            }
        }
    }
    
    func getClothingItems(for outfit: Outfit) -> [ClothingItem] {
        outfit.items.compactMap { itemId in
            items.first { $0.id == itemId }
        }
    }
    
    // MARK: - Persistence
    private func saveItems() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: itemsKey)
        }
    }
    
    private func loadItems() {
        if let data = UserDefaults.standard.data(forKey: itemsKey),
           let decoded = try? JSONDecoder().decode([ClothingItem].self, from: data) {
            items = decoded
        }
    }
    
    private func saveOutfits() {
        if let encoded = try? JSONEncoder().encode(outfits) {
            UserDefaults.standard.set(encoded, forKey: outfitsKey)
        }
    }
    
    private func loadOutfits() {
        if let data = UserDefaults.standard.data(forKey: outfitsKey),
           let decoded = try? JSONDecoder().decode([Outfit].self, from: data) {
            outfits = decoded
        }
    }
    
    // MARK: - Export/Import
    func exportWardrobe() -> Data? {
        let exportData = WardrobeExport(items: items, outfits: outfits)
        return try? JSONEncoder().encode(exportData)
    }
    
    func importWardrobe(from data: Data) throws {
        let importData = try JSONDecoder().decode(WardrobeExport.self, from: data)
        items.append(contentsOf: importData.items)
        outfits.append(contentsOf: importData.outfits)
        saveItems()
        saveOutfits()
    }
    
    // MARK: - Sample Data
    func loadSampleData() {
        items = ClothingItem.sampleItems
        saveItems()
    }
    
    func clearAllData() {
        items.removeAll()
        outfits.removeAll()
        saveItems()
        saveOutfits()
    }
}

// MARK: - Export Model
struct WardrobeExport: Codable {
    let items: [ClothingItem]
    let outfits: [Outfit]
    let exportDate: Date
    let version: String
    
    init(items: [ClothingItem], outfits: [Outfit]) {
        self.items = items
        self.outfits = outfits
        self.exportDate = Date()
        self.version = "1.0"
    }
}
