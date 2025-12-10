import SwiftUI
import Foundation

// MARK: - Clothing Category
enum ClothingCategory: String, CaseIterable, Codable, Identifiable {
    case tops = "Tops"
    case bottoms = "Bottoms"
    case outerwear = "Outerwear"
    case dresses = "Dresses"
    case shoes = "Shoes"
    case accessories = "Accessories"
    case bags = "Bags"
    case hats = "Hats"
    case jewelry = "Jewelry"
    case scarves = "Scarves"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .tops: return "tshirt.fill"
        case .bottoms: return "figure.stand"
        case .outerwear: return "cloud.snow.fill"
        case .dresses: return "figure.dress.line.vertical.figure"
        case .shoes: return "shoe.fill"
        case .accessories: return "sunglasses"
        case .bags: return "bag.fill"
        case .hats: return "eyebrow"
        case .jewelry: return "sparkles"
        case .scarves: return "wind"
        }
    }
    
    var color: Color {
        switch self {
        case .tops: return .blue
        case .bottoms: return .indigo
        case .outerwear: return .orange
        case .dresses: return .pink
        case .shoes: return .brown
        case .accessories: return .purple
        case .bags: return .teal
        case .hats: return .mint
        case .jewelry: return .yellow
        case .scarves: return .cyan
        }
    }
}

// MARK: - Clothing Subcategory
enum ClothingSubcategory: String, CaseIterable, Codable {
    // Tops
    case tshirt = "T-Shirt"
    case shirt = "Shirt"
    case blouse = "Blouse"
    case sweater = "Sweater"
    case hoodie = "Hoodie"
    case tankTop = "Tank Top"
    case polo = "Polo"
    case cardigan = "Cardigan"
    
    // Bottoms
    case jeans = "Jeans"
    case trousers = "Trousers"
    case shorts = "Shorts"
    case skirt = "Skirt"
    case leggings = "Leggings"
    case chinos = "Chinos"
    
    // Outerwear
    case jacket = "Jacket"
    case coat = "Coat"
    case blazer = "Blazer"
    case vest = "Vest"
    case parka = "Parka"
    case trenchCoat = "Trench Coat"
    case downJacket = "Down Jacket"
    
    // Dresses
    case casualDress = "Casual Dress"
    case formalDress = "Formal Dress"
    case maxiDress = "Maxi Dress"
    case miniDress = "Mini Dress"
    
    // Shoes
    case sneakers = "Sneakers"
    case boots = "Boots"
    case sandals = "Sandals"
    case heels = "Heels"
    case loafers = "Loafers"
    case oxfords = "Oxfords"
    case slippers = "Slippers"
    
    // Accessories
    case sunglasses = "Sunglasses"
    case belt = "Belt"
    case watch = "Watch"
    case gloves = "Gloves"
    
    // Bags
    case backpack = "Backpack"
    case handbag = "Handbag"
    case clutch = "Clutch"
    case tote = "Tote"
    case crossbody = "Crossbody"
    
    // Hats
    case cap = "Cap"
    case beanie = "Beanie"
    case fedora = "Fedora"
    case sunHat = "Sun Hat"
    
    // Jewelry
    case necklace = "Necklace"
    case bracelet = "Bracelet"
    case earrings = "Earrings"
    case ring = "Ring"
    
    // Scarves
    case scarf = "Scarf"
    case shawl = "Shawl"
    
    var category: ClothingCategory {
        switch self {
        case .tshirt, .shirt, .blouse, .sweater, .hoodie, .tankTop, .polo, .cardigan:
            return .tops
        case .jeans, .trousers, .shorts, .skirt, .leggings, .chinos:
            return .bottoms
        case .jacket, .coat, .blazer, .vest, .parka, .trenchCoat, .downJacket:
            return .outerwear
        case .casualDress, .formalDress, .maxiDress, .miniDress:
            return .dresses
        case .sneakers, .boots, .sandals, .heels, .loafers, .oxfords, .slippers:
            return .shoes
        case .sunglasses, .belt, .watch, .gloves:
            return .accessories
        case .backpack, .handbag, .clutch, .tote, .crossbody:
            return .bags
        case .cap, .beanie, .fedora, .sunHat:
            return .hats
        case .necklace, .bracelet, .earrings, .ring:
            return .jewelry
        case .scarf, .shawl:
            return .scarves
        }
    }
}

// MARK: - Clothing Color
enum ClothingColor: String, CaseIterable, Codable {
    case black = "Black"
    case white = "White"
    case gray = "Gray"
    case navy = "Navy"
    case blue = "Blue"
    case red = "Red"
    case pink = "Pink"
    case purple = "Purple"
    case green = "Green"
    case yellow = "Yellow"
    case orange = "Orange"
    case brown = "Brown"
    case beige = "Beige"
    case cream = "Cream"
    case multicolor = "Multicolor"
    
    var uiColor: Color {
        switch self {
        case .black: return .black
        case .white: return .white
        case .gray: return .gray
        case .navy: return Color(red: 0, green: 0, blue: 0.5)
        case .blue: return .blue
        case .red: return .red
        case .pink: return .pink
        case .purple: return .purple
        case .green: return .green
        case .yellow: return .yellow
        case .orange: return .orange
        case .brown: return .brown
        case .beige: return Color(red: 0.96, green: 0.96, blue: 0.86)
        case .cream: return Color(red: 1, green: 0.99, blue: 0.82)
        case .multicolor: return .clear
        }
    }
}

// MARK: - Clothing Style
enum ClothingStyle: String, CaseIterable, Codable {
    case casual = "Casual"
    case formal = "Formal"
    case sporty = "Sporty"
    case elegant = "Elegant"
    case streetwear = "Streetwear"
    case bohemian = "Bohemian"
    case minimalist = "Minimalist"
    case vintage = "Vintage"
    case preppy = "Preppy"
    case romantic = "Romantic"
}

// MARK: - Season Suitability
enum SeasonSuitability: String, CaseIterable, Codable {
    case spring = "Spring"
    case summer = "Summer"
    case autumn = "Autumn"
    case winter = "Winter"
    case allSeason = "All Season"
}

// MARK: - Warmth Level
enum WarmthLevel: Int, CaseIterable, Codable {
    case veryCool = 1      // Tank tops, shorts
    case cool = 2          // T-shirts, thin fabrics
    case moderate = 3      // Regular shirts, jeans
    case warm = 4          // Sweaters, thick pants
    case veryWarm = 5      // Coats, down jackets
    
    var description: String {
        switch self {
        case .veryCool: return "Very Light"
        case .cool: return "Light"
        case .moderate: return "Moderate"
        case .warm: return "Warm"
        case .veryWarm: return "Very Warm"
        }
    }
}

// MARK: - Clothing Item Model
struct ClothingItem: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var category: ClothingCategory
    var subcategory: ClothingSubcategory?
    var colors: [ClothingColor]
    var styles: [ClothingStyle]
    var seasons: [SeasonSuitability]
    var warmthLevel: WarmthLevel
    var brand: String?
    var notes: String?
    var imageData: Data?
    var maskedImageData: Data?  // Background removed image
    var dateAdded: Date
    var lastWorn: Date?
    var wearCount: Int
    var isFavorite: Bool
    var tags: [String]
    
    init(
        id: UUID = UUID(),
        name: String,
        category: ClothingCategory,
        subcategory: ClothingSubcategory? = nil,
        colors: [ClothingColor] = [],
        styles: [ClothingStyle] = [.casual],
        seasons: [SeasonSuitability] = [.allSeason],
        warmthLevel: WarmthLevel = .moderate,
        brand: String? = nil,
        notes: String? = nil,
        imageData: Data? = nil,
        maskedImageData: Data? = nil,
        dateAdded: Date = Date(),
        lastWorn: Date? = nil,
        wearCount: Int = 0,
        isFavorite: Bool = false,
        tags: [String] = []
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.subcategory = subcategory
        self.colors = colors
        self.styles = styles
        self.seasons = seasons
        self.warmthLevel = warmthLevel
        self.brand = brand
        self.notes = notes
        self.imageData = imageData
        self.maskedImageData = maskedImageData
        self.dateAdded = dateAdded
        self.lastWorn = lastWorn
        self.wearCount = wearCount
        self.isFavorite = isFavorite
        self.tags = tags
    }
    
    var image: UIImage? {
        guard let data = maskedImageData ?? imageData else { return nil }
        return UIImage(data: data)
    }
    
    var displayImage: Image {
        if let uiImage = image {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: category.icon)
    }
    
    static func == (lhs: ClothingItem, rhs: ClothingItem) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Sample Data
extension ClothingItem {
    static let sampleItems: [ClothingItem] = [
        ClothingItem(
            name: "White T-Shirt",
            category: .tops,
            subcategory: .tshirt,
            colors: [.white],
            styles: [.casual, .minimalist],
            seasons: [.spring, .summer],
            warmthLevel: .cool
        ),
        ClothingItem(
            name: "Blue Jeans",
            category: .bottoms,
            subcategory: .jeans,
            colors: [.blue],
            styles: [.casual],
            seasons: [.allSeason],
            warmthLevel: .moderate
        ),
        ClothingItem(
            name: "Black Leather Jacket",
            category: .outerwear,
            subcategory: .jacket,
            colors: [.black],
            styles: [.streetwear],
            seasons: [.autumn, .spring],
            warmthLevel: .warm
        ),
        ClothingItem(
            name: "White Sneakers",
            category: .shoes,
            subcategory: .sneakers,
            colors: [.white],
            styles: [.casual, .sporty],
            seasons: [.allSeason],
            warmthLevel: .moderate
        )
    ]
}
