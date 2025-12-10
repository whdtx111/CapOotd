import Foundation
import SwiftUI

// MARK: - User Preferences
class UserPreferences: ObservableObject, Codable {
    @Published var preferredStyles: [ClothingStyle]
    @Published var favoriteColors: [ClothingColor]
    @Published var temperatureSensitivity: TemperatureSensitivity
    @Published var preferredOccasions: [Occasion]
    @Published var aiProvider: AIProvider
    @Published var apiKey: String
    @Published var useMetricUnits: Bool
    @Published var notificationsEnabled: Bool
    @Published var dailyRecommendationTime: Date
    @Published var userName: String
    @Published var profileImageData: Data?
    
    enum CodingKeys: String, CodingKey {
        case preferredStyles, favoriteColors, temperatureSensitivity
        case preferredOccasions, aiProvider, apiKey, useMetricUnits
        case notificationsEnabled, dailyRecommendationTime, userName, profileImageData
    }
    
    init(
        preferredStyles: [ClothingStyle] = [.casual, .minimalist],
        favoriteColors: [ClothingColor] = [.black, .white, .navy],
        temperatureSensitivity: TemperatureSensitivity = .normal,
        preferredOccasions: [Occasion] = [.casual, .work],
        aiProvider: AIProvider = .openAI,
        apiKey: String = "",
        useMetricUnits: Bool = true,
        notificationsEnabled: Bool = true,
        dailyRecommendationTime: Date = Calendar.current.date(bySettingHour: 7, minute: 30, second: 0, of: Date()) ?? Date(),
        userName: String = "",
        profileImageData: Data? = nil
    ) {
        self.preferredStyles = preferredStyles
        self.favoriteColors = favoriteColors
        self.temperatureSensitivity = temperatureSensitivity
        self.preferredOccasions = preferredOccasions
        self.aiProvider = aiProvider
        self.apiKey = apiKey
        self.useMetricUnits = useMetricUnits
        self.notificationsEnabled = notificationsEnabled
        self.dailyRecommendationTime = dailyRecommendationTime
        self.userName = userName
        self.profileImageData = profileImageData
    }
    
    required init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        preferredStyles = try container.decodeIfPresent([ClothingStyle].self, forKey: .preferredStyles) ?? [.casual]
        favoriteColors = try container.decodeIfPresent([ClothingColor].self, forKey: .favoriteColors) ?? [.black, .white]
        temperatureSensitivity = try container.decodeIfPresent(TemperatureSensitivity.self, forKey: .temperatureSensitivity) ?? .normal
        preferredOccasions = try container.decodeIfPresent([Occasion].self, forKey: .preferredOccasions) ?? [.casual]
        aiProvider = try container.decodeIfPresent(AIProvider.self, forKey: .aiProvider) ?? .openAI
        apiKey = try container.decodeIfPresent(String.self, forKey: .apiKey) ?? ""
        useMetricUnits = try container.decodeIfPresent(Bool.self, forKey: .useMetricUnits) ?? true
        notificationsEnabled = try container.decodeIfPresent(Bool.self, forKey: .notificationsEnabled) ?? true
        dailyRecommendationTime = try container.decodeIfPresent(Date.self, forKey: .dailyRecommendationTime) ?? Date()
        userName = try container.decodeIfPresent(String.self, forKey: .userName) ?? ""
        profileImageData = try container.decodeIfPresent(Data.self, forKey: .profileImageData)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(preferredStyles, forKey: .preferredStyles)
        try container.encode(favoriteColors, forKey: .favoriteColors)
        try container.encode(temperatureSensitivity, forKey: .temperatureSensitivity)
        try container.encode(preferredOccasions, forKey: .preferredOccasions)
        try container.encode(aiProvider, forKey: .aiProvider)
        try container.encode(apiKey, forKey: .apiKey)
        try container.encode(useMetricUnits, forKey: .useMetricUnits)
        try container.encode(notificationsEnabled, forKey: .notificationsEnabled)
        try container.encode(dailyRecommendationTime, forKey: .dailyRecommendationTime)
        try container.encode(userName, forKey: .userName)
        try container.encodeIfPresent(profileImageData, forKey: .profileImageData)
    }
}

// MARK: - Temperature Sensitivity
enum TemperatureSensitivity: String, CaseIterable, Codable {
    case coldSensitive = "Cold Sensitive"
    case normal = "Normal"
    case heatSensitive = "Heat Sensitive"
    
    var temperatureAdjustment: Double {
        switch self {
        case .coldSensitive: return 3   // Feel colder, recommend warmer clothes
        case .normal: return 0
        case .heatSensitive: return -3  // Feel warmer, recommend lighter clothes
        }
    }
    
    var description: String {
        switch self {
        case .coldSensitive: return "You tend to feel cold easily"
        case .normal: return "You have average temperature tolerance"
        case .heatSensitive: return "You tend to feel hot easily"
        }
    }
}

// MARK: - AI Provider
enum AIProvider: String, CaseIterable, Codable, Identifiable {
    case openAI = "OpenAI"
    case anthropic = "Anthropic"
    case google = "Google AI"
    case local = "On-Device"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .openAI: return "brain.head.profile"
        case .anthropic: return "sparkles"
        case .google: return "g.circle.fill"
        case .local: return "iphone"
        }
    }
    
    var description: String {
        switch self {
        case .openAI: return "GPT-4 Vision for clothing recognition"
        case .anthropic: return "Claude for intelligent recommendations"
        case .google: return "Gemini for multi-modal analysis"
        case .local: return "On-device Vision framework (no API needed)"
        }
    }
    
    var requiresAPIKey: Bool {
        self != .local
    }
    
    var baseURL: String {
        switch self {
        case .openAI: return "https://api.openai.com/v1"
        case .anthropic: return "https://api.anthropic.com/v1"
        case .google: return "https://generativelanguage.googleapis.com/v1"
        case .local: return ""
        }
    }
}

// MARK: - Storage
extension UserPreferences {
    private static let storageKey = "userPreferences"
    
    func save() {
        if let encoded = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }
    
    static func load() -> UserPreferences {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let preferences = try? JSONDecoder().decode(UserPreferences.self, from: data) else {
            return UserPreferences()
        }
        return preferences
    }
}
