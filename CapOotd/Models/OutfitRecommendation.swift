import Foundation
import SwiftUI

// MARK: - Outfit Model
struct Outfit: Identifiable, Codable {
    let id: UUID
    var name: String
    var items: [UUID]  // ClothingItem IDs
    var occasion: Occasion
    var style: ClothingStyle
    var season: SeasonSuitability
    var dateCreated: Date
    var lastWorn: Date?
    var isFavorite: Bool
    var notes: String?
    var previewImageData: Data?
    
    init(
        id: UUID = UUID(),
        name: String,
        items: [UUID],
        occasion: Occasion = .casual,
        style: ClothingStyle = .casual,
        season: SeasonSuitability = .allSeason,
        dateCreated: Date = Date(),
        lastWorn: Date? = nil,
        isFavorite: Bool = false,
        notes: String? = nil,
        previewImageData: Data? = nil
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.occasion = occasion
        self.style = style
        self.season = season
        self.dateCreated = dateCreated
        self.lastWorn = lastWorn
        self.isFavorite = isFavorite
        self.notes = notes
        self.previewImageData = previewImageData
    }
}

// MARK: - Outfit Recommendation
struct OutfitRecommendation: Identifiable {
    let id: UUID
    let outfit: Outfit
    let clothingItems: [ClothingItem]
    let matchScore: Double  // 0-100
    let reasons: [String]
    let weatherSuitability: Double
    let styleSuitability: Double
    let occasionSuitability: Double
    
    init(
        id: UUID = UUID(),
        outfit: Outfit,
        clothingItems: [ClothingItem],
        matchScore: Double,
        reasons: [String],
        weatherSuitability: Double,
        styleSuitability: Double,
        occasionSuitability: Double
    ) {
        self.id = id
        self.outfit = outfit
        self.clothingItems = clothingItems
        self.matchScore = matchScore
        self.reasons = reasons
        self.weatherSuitability = weatherSuitability
        self.styleSuitability = styleSuitability
        self.occasionSuitability = occasionSuitability
    }
    
    var scoreGrade: String {
        switch matchScore {
        case 90...100: return "Perfect Match"
        case 75..<90: return "Great Match"
        case 60..<75: return "Good Match"
        case 40..<60: return "Decent Match"
        default: return "Possible Match"
        }
    }
    
    var scoreColor: Color {
        switch matchScore {
        case 90...100: return .green
        case 75..<90: return .mint
        case 60..<75: return .yellow
        case 40..<60: return .orange
        default: return .red
        }
    }
}

// MARK: - Occasion
enum Occasion: String, CaseIterable, Codable, Identifiable {
    case casual = "Casual"
    case work = "Work"
    case formal = "Formal"
    case date = "Date"
    case party = "Party"
    case sports = "Sports"
    case travel = "Travel"
    case beach = "Beach"
    case wedding = "Wedding"
    case interview = "Interview"
    case meeting = "Business Meeting"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .casual: return "cup.and.saucer.fill"
        case .work: return "briefcase.fill"
        case .formal: return "sparkles"
        case .date: return "heart.fill"
        case .party: return "party.popper.fill"
        case .sports: return "figure.run"
        case .travel: return "airplane"
        case .beach: return "beach.umbrella.fill"
        case .wedding: return "gift.fill"
        case .interview: return "person.badge.clock.fill"
        case .meeting: return "person.3.fill"
        }
    }
    
    var description: String {
        switch self {
        case .casual: return "Relaxed everyday activities"
        case .work: return "Professional office setting"
        case .formal: return "Elegant events and occasions"
        case .date: return "Romantic outings"
        case .party: return "Social gatherings and celebrations"
        case .sports: return "Physical activities and exercise"
        case .travel: return "Comfortable for journeys"
        case .beach: return "Beach and pool activities"
        case .wedding: return "Wedding ceremonies and receptions"
        case .interview: return "Job interviews and assessments"
        case .meeting: return "Professional business meetings"
        }
    }
    
    var recommendedStyles: [ClothingStyle] {
        switch self {
        case .casual: return [.casual, .streetwear, .minimalist]
        case .work: return [.minimalist, .formal, .preppy]
        case .formal: return [.formal, .elegant]
        case .date: return [.elegant, .romantic, .casual]
        case .party: return [.streetwear, .elegant, .bohemian]
        case .sports: return [.sporty]
        case .travel: return [.casual, .minimalist, .sporty]
        case .beach: return [.casual, .bohemian]
        case .wedding: return [.formal, .elegant]
        case .interview: return [.formal, .minimalist, .preppy]
        case .meeting: return [.formal, .minimalist]
        }
    }
}

// MARK: - Companion Type
enum CompanionType: String, CaseIterable, Codable, Identifiable {
    case alone = "Solo"
    case friends = "Friends"
    case family = "Family"
    case elders = "Elders"
    case partner = "Partner"
    case colleagues = "Colleagues"
    case clients = "Clients"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .alone: return "person.fill"
        case .friends: return "person.2.fill"
        case .family: return "figure.2.and.child.holdinghands"
        case .elders: return "person.2.wave.2.fill"
        case .partner: return "heart.circle.fill"
        case .colleagues: return "person.3.fill"
        case .clients: return "person.badge.shield.checkmark.fill"
        }
    }
    
    var dressCodeAdvice: String {
        switch self {
        case .alone: return "Wear whatever makes you comfortable"
        case .friends: return "Casual and relaxed, express yourself"
        case .family: return "Neat and appropriate, comfortable for activities"
        case .elders: return "Respectful and modest, avoid overly casual looks"
        case .partner: return "Put in effort, dress to impress"
        case .colleagues: return "Professional yet approachable"
        case .clients: return "Professional and polished"
        }
    }
    
    var formalityLevel: Int {
        switch self {
        case .alone: return 1
        case .friends: return 2
        case .family: return 3
        case .partner: return 4
        case .elders: return 5
        case .colleagues: return 6
        case .clients: return 7
        }
    }
}

// MARK: - Outfit Request
struct OutfitRequest: Codable {
    let weather: WeatherData?
    let occasion: Occasion
    let companion: CompanionType
    let preferredStyle: ClothingStyle?
    let colorPreferences: [ClothingColor]?
    let excludeItems: [UUID]?
    let mustIncludeItems: [UUID]?
    let notes: String?
    
    init(
        weather: WeatherData? = nil,
        occasion: Occasion = .casual,
        companion: CompanionType = .alone,
        preferredStyle: ClothingStyle? = nil,
        colorPreferences: [ClothingColor]? = nil,
        excludeItems: [UUID]? = nil,
        mustIncludeItems: [UUID]? = nil,
        notes: String? = nil
    ) {
        self.weather = weather
        self.occasion = occasion
        self.companion = companion
        self.preferredStyle = preferredStyle
        self.colorPreferences = colorPreferences
        self.excludeItems = excludeItems
        self.mustIncludeItems = mustIncludeItems
        self.notes = notes
    }
}
