import Foundation
import UIKit
import SwiftUI

// MARK: - Outfit Generator
@MainActor
class OutfitGenerator: ObservableObject {
    @Published var recommendations: [OutfitRecommendation] = []
    @Published var isGenerating = false
    
    private let aiService: AIService
    private let imageService = ImageRecognitionService()
    
    init(aiService: AIService = AIService()) {
        self.aiService = aiService
    }
    
    // MARK: - Generate Recommendations
    func generateRecommendations(
        context: SceneContext,
        wardrobe: [ClothingItem],
        count: Int = 3
    ) async -> [OutfitRecommendation] {
        isGenerating = true
        defer { isGenerating = false }
        
        var results: [OutfitRecommendation] = []
        
        // Filter items by season and weather
        let suitableItems = filterSuitableItems(wardrobe, for: context)
        
        // Group items by category
        let groupedItems = Dictionary(grouping: suitableItems, by: \.category)
        
        // Generate outfit combinations
        for _ in 0..<count {
            if let outfit = createOutfit(from: groupedItems, context: context) {
                let items = outfit.items.compactMap { id in
                    wardrobe.first { $0.id == id }
                }
                
                let score = calculateMatchScore(items: items, context: context)
                
                let recommendation = OutfitRecommendation(
                    outfit: outfit,
                    clothingItems: items,
                    matchScore: score.total,
                    reasons: generateReasons(items: items, context: context),
                    weatherSuitability: score.weather,
                    styleSuitability: score.style,
                    occasionSuitability: score.occasion
                )
                
                results.append(recommendation)
            }
        }
        
        // Sort by match score
        recommendations = results.sorted { $0.matchScore > $1.matchScore }
        return recommendations
    }
    
    // MARK: - Filter Suitable Items
    private func filterSuitableItems(_ items: [ClothingItem], for context: SceneContext) -> [ClothingItem] {
        var filtered = items
        
        // Filter by weather
        if let weather = context.weather {
            let requiredWarmth = weather.temperatureRange.recommendedWarmthLevel
            let warmthRange = max(1, requiredWarmth.rawValue - 1)...min(5, requiredWarmth.rawValue + 1)
            
            filtered = filtered.filter { item in
                warmthRange.contains(item.warmthLevel.rawValue)
            }
            
            // Filter out inappropriate items for conditions
            if weather.isRainy {
                // Prefer items that aren't easily damaged by water
                filtered = filtered.filter { item in
                    item.category != .jewelry || item.subcategory != .earrings
                }
            }
        }
        
        // Filter by season
        let currentSeason = getCurrentSeason()
        filtered = filtered.filter { item in
            item.seasons.contains(currentSeason) || item.seasons.contains(.allSeason)
        }
        
        return filtered
    }
    
    // MARK: - Create Outfit
    private func createOutfit(
        from groupedItems: [ClothingCategory: [ClothingItem]],
        context: SceneContext
    ) -> Outfit? {
        var selectedItems: [UUID] = []
        
        // Essential: Top (or dress)
        if let dresses = groupedItems[.dresses], !dresses.isEmpty,
           context.occasion == .formal || context.occasion == .date || context.occasion == .party {
            if let dress = dresses.randomElement() {
                selectedItems.append(dress.id)
            }
        } else {
            // Select top
            if let tops = groupedItems[.tops], let top = selectBestItem(from: tops, for: context) {
                selectedItems.append(top.id)
            }
            
            // Select bottom
            if let bottoms = groupedItems[.bottoms], let bottom = selectBestItem(from: bottoms, for: context) {
                selectedItems.append(bottom.id)
            }
        }
        
        // Outerwear (based on weather)
        if let weather = context.weather,
           weather.temperatureRange == .cold || weather.temperatureRange == .cool || weather.temperatureRange == .freezing {
            if let outerwear = groupedItems[.outerwear], let jacket = selectBestItem(from: outerwear, for: context) {
                selectedItems.append(jacket.id)
            }
        }
        
        // Shoes
        if let shoes = groupedItems[.shoes], let shoe = selectBestItem(from: shoes, for: context) {
            selectedItems.append(shoe.id)
        }
        
        // Accessories (optional, based on occasion)
        if context.occasion == .date || context.occasion == .formal || context.occasion == .party {
            if let accessories = groupedItems[.accessories], let accessory = accessories.randomElement() {
                selectedItems.append(accessory.id)
            }
            if let jewelry = groupedItems[.jewelry], let piece = jewelry.randomElement() {
                selectedItems.append(piece.id)
            }
        }
        
        // Bag (if needed)
        if context.duration != .brief {
            if let bags = groupedItems[.bags], let bag = selectBestItem(from: bags, for: context) {
                selectedItems.append(bag.id)
            }
        }
        
        guard !selectedItems.isEmpty else { return nil }
        
        let style = determineOutfitStyle(for: context)
        
        return Outfit(
            name: "\(context.occasion.rawValue) Look",
            items: selectedItems,
            occasion: context.occasion,
            style: style,
            season: getCurrentSeason()
        )
    }
    
    // MARK: - Select Best Item
    private func selectBestItem(from items: [ClothingItem], for context: SceneContext) -> ClothingItem? {
        let recommendedStyles = context.occasion.recommendedStyles
        
        // Score each item
        let scored = items.map { item -> (item: ClothingItem, score: Double) in
            var score: Double = 50
            
            // Style match
            if !Set(item.styles).isDisjoint(with: Set(recommendedStyles)) {
                score += 20
            }
            
            // Favorite bonus
            if item.isFavorite {
                score += 10
            }
            
            // Recently worn penalty (variety)
            if let lastWorn = item.lastWorn,
               Date().timeIntervalSince(lastWorn) < 7 * 24 * 60 * 60 {
                score -= 15
            }
            
            // Never worn bonus
            if item.wearCount == 0 {
                score += 5
            }
            
            return (item, score)
        }
        
        // Weighted random selection
        let totalScore = scored.reduce(0) { $0 + max($1.score, 1) }
        var random = Double.random(in: 0..<totalScore)
        
        for (item, score) in scored {
            random -= max(score, 1)
            if random <= 0 {
                return item
            }
        }
        
        return items.randomElement()
    }
    
    // MARK: - Calculate Match Score
    private func calculateMatchScore(
        items: [ClothingItem],
        context: SceneContext
    ) -> (total: Double, weather: Double, style: Double, occasion: Double) {
        var weatherScore: Double = 70
        var styleScore: Double = 70
        var occasionScore: Double = 70
        
        // Weather suitability
        if let weather = context.weather {
            let requiredWarmth = weather.temperatureRange.recommendedWarmthLevel.rawValue
            let avgWarmth = items.map(\.warmthLevel.rawValue).reduce(0, +) / max(items.count, 1)
            let warmthDiff = abs(requiredWarmth - avgWarmth)
            weatherScore = max(0, 100 - Double(warmthDiff) * 20)
            
            // Bonus for appropriate items
            if weather.isRainy && items.contains(where: { $0.subcategory == .boots }) {
                weatherScore += 10
            }
        }
        
        // Style consistency
        let allStyles = items.flatMap(\.styles)
        let styleSet = Set(allStyles)
        if styleSet.count <= 2 {
            styleScore = 90
        } else if styleSet.count <= 3 {
            styleScore = 75
        } else {
            styleScore = 60
        }
        
        // Occasion match
        let recommendedStyles = Set(context.occasion.recommendedStyles)
        let matchingStyles = styleSet.intersection(recommendedStyles)
        occasionScore = Double(matchingStyles.count) / Double(max(recommendedStyles.count, 1)) * 100
        
        // Color harmony bonus
        let colors = items.flatMap(\.colors)
        if isColorHarmonious(colors) {
            styleScore += 10
        }
        
        // Clamp scores
        weatherScore = min(100, max(0, weatherScore))
        styleScore = min(100, max(0, styleScore))
        occasionScore = min(100, max(0, occasionScore))
        
        let total = (weatherScore + styleScore + occasionScore) / 3
        
        return (total, weatherScore, styleScore, occasionScore)
    }
    
    // MARK: - Color Harmony
    private func isColorHarmonious(_ colors: [ClothingColor]) -> Bool {
        let colorSet = Set(colors)
        
        // Neutrals go with everything
        let neutrals: Set<ClothingColor> = [.black, .white, .gray, .beige, .cream, .navy]
        let nonNeutrals = colorSet.subtracting(neutrals)
        
        // If mostly neutrals, it's harmonious
        if nonNeutrals.count <= 1 {
            return true
        }
        
        // Check for complementary or analogous colors
        // Simplified check
        return nonNeutrals.count <= 2
    }
    
    // MARK: - Generate Reasons
    private func generateReasons(items: [ClothingItem], context: SceneContext) -> [String] {
        var reasons: [String] = []
        
        // Weather reason
        if let weather = context.weather {
            reasons.append("Suitable for \(weather.temperatureString) \(weather.condition.rawValue.lowercased()) weather")
        }
        
        // Occasion reason
        reasons.append("Appropriate for \(context.occasion.rawValue.lowercased()) settings")
        
        // Companion reason
        reasons.append(context.companion.dressCodeAdvice)
        
        // Style reason
        let styles = Set(items.flatMap(\.styles))
        if let mainStyle = styles.first {
            reasons.append("\(mainStyle.rawValue) style that works well together")
        }
        
        return reasons
    }
    
    // MARK: - Helper Methods
    private func getCurrentSeason() -> SeasonSuitability {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .autumn
        default: return .winter
        }
    }
    
    private func determineOutfitStyle(for context: SceneContext) -> ClothingStyle {
        context.occasion.recommendedStyles.first ?? .casual
    }
    
    // MARK: - Generate Preview Image
    func generatePreviewImage(for recommendation: OutfitRecommendation) async -> UIImage? {
        let items = recommendation.clothingItems
        
        var topImage: UIImage?
        var bottomImage: UIImage?
        var shoesImage: UIImage?
        var accessoryImages: [UIImage] = []
        
        for item in items {
            guard let image = item.image else { continue }
            
            switch item.category {
            case .tops, .outerwear:
                if topImage == nil {
                    topImage = image
                }
            case .bottoms, .dresses:
                if bottomImage == nil {
                    bottomImage = image
                }
            case .shoes:
                if shoesImage == nil {
                    shoesImage = image
                }
            case .accessories, .bags, .hats, .jewelry, .scarves:
                accessoryImages.append(image)
            }
        }
        
        return imageService.createMannequinPreview(
            top: topImage,
            bottom: bottomImage,
            shoes: shoesImage,
            accessories: accessoryImages
        )
    }
}
