import Foundation
import SwiftUI

// MARK: - Scene Context
struct SceneContext: Codable, Identifiable {
    let id: UUID
    var weather: WeatherData?
    var occasion: Occasion
    var companion: CompanionType
    var timeOfDay: TimeOfDay
    var activityLevel: ActivityLevel
    var indoorOutdoor: IndoorOutdoor
    var duration: Duration
    var specialRequirements: [SpecialRequirement]
    var notes: String?
    
    init(
        id: UUID = UUID(),
        weather: WeatherData? = nil,
        occasion: Occasion = .casual,
        companion: CompanionType = .alone,
        timeOfDay: TimeOfDay = .afternoon,
        activityLevel: ActivityLevel = .moderate,
        indoorOutdoor: IndoorOutdoor = .mixed,
        duration: Duration = .halfDay,
        specialRequirements: [SpecialRequirement] = [],
        notes: String? = nil
    ) {
        self.id = id
        self.weather = weather
        self.occasion = occasion
        self.companion = companion
        self.timeOfDay = timeOfDay
        self.activityLevel = activityLevel
        self.indoorOutdoor = indoorOutdoor
        self.duration = duration
        self.specialRequirements = specialRequirements
        self.notes = notes
    }
}

// MARK: - Time of Day
enum TimeOfDay: String, CaseIterable, Codable {
    case morning = "Morning"
    case afternoon = "Afternoon"
    case evening = "Evening"
    case night = "Night"
    case allDay = "All Day"
    
    var icon: String {
        switch self {
        case .morning: return "sunrise.fill"
        case .afternoon: return "sun.max.fill"
        case .evening: return "sunset.fill"
        case .night: return "moon.stars.fill"
        case .allDay: return "clock.fill"
        }
    }
    
    var lightingAdvice: String {
        switch self {
        case .morning: return "Natural light, softer colors work well"
        case .afternoon: return "Bright conditions, consider sun protection"
        case .evening: return "Transitional lighting, versatile colors"
        case .night: return "Artificial lighting, darker or jewel tones"
        case .allDay: return "Choose versatile pieces that work in all lighting"
        }
    }
    
    static func current() -> TimeOfDay {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return .morning
        case 12..<17: return .afternoon
        case 17..<21: return .evening
        default: return .night
        }
    }
}

// MARK: - Activity Level
enum ActivityLevel: String, CaseIterable, Codable {
    case sedentary = "Sedentary"
    case light = "Light"
    case moderate = "Moderate"
    case active = "Active"
    case intense = "Intense"
    
    var icon: String {
        switch self {
        case .sedentary: return "figure.seated.side"
        case .light: return "figure.walk"
        case .moderate: return "figure.hiking"
        case .active: return "figure.run"
        case .intense: return "figure.strengthtraining.traditional"
        }
    }
    
    var clothingAdvice: String {
        switch self {
        case .sedentary: return "Comfort is key, can prioritize style"
        case .light: return "Comfortable everyday wear"
        case .moderate: return "Breathable fabrics, easy movement"
        case .active: return "Athletic or stretchy materials"
        case .intense: return "Performance wear recommended"
        }
    }
    
    var temperatureAdjustment: Double {
        switch self {
        case .sedentary: return 0
        case .light: return 1
        case .moderate: return 2
        case .active: return 4
        case .intense: return 6
        }
    }
}

// MARK: - Indoor/Outdoor
enum IndoorOutdoor: String, CaseIterable, Codable {
    case indoor = "Indoor"
    case outdoor = "Outdoor"
    case mixed = "Mixed"
    
    var icon: String {
        switch self {
        case .indoor: return "building.2.fill"
        case .outdoor: return "tree.fill"
        case .mixed: return "arrow.left.arrow.right"
        }
    }
    
    var description: String {
        switch self {
        case .indoor: return "Climate controlled environment"
        case .outdoor: return "Exposed to weather conditions"
        case .mixed: return "Both indoor and outdoor activities"
        }
    }
}

// MARK: - Duration
enum Duration: String, CaseIterable, Codable {
    case brief = "Brief (< 2 hours)"
    case halfDay = "Half Day"
    case fullDay = "Full Day"
    case overnight = "Overnight"
    
    var icon: String {
        switch self {
        case .brief: return "clock.badge.checkmark.fill"
        case .halfDay: return "clock.fill"
        case .fullDay: return "sun.max.fill"
        case .overnight: return "moon.zzz.fill"
        }
    }
    
    var layeringAdvice: String {
        switch self {
        case .brief: return "Single outfit should suffice"
        case .halfDay: return "Consider temperature changes"
        case .fullDay: return "Plan for weather transitions, layers recommended"
        case .overnight: return "Pack extra layers and comfortable options"
        }
    }
}

// MARK: - Special Requirements
enum SpecialRequirement: String, CaseIterable, Codable {
    case photoOpportunity = "Photo Ready"
    case comfortPriority = "Comfort Priority"
    case dressingUp = "Dressing Up"
    case keepingWarm = "Stay Warm"
    case stayingCool = "Stay Cool"
    case waterproof = "Waterproof"
    case formal = "Formal"
    case culturalSensitivity = "Cultural Sensitivity"
    case easyMovement = "Easy Movement"
    case professionalImage = "Professional Image"
    
    var icon: String {
        switch self {
        case .photoOpportunity: return "camera.fill"
        case .comfortPriority: return "bed.double.fill"
        case .dressingUp: return "sparkles"
        case .keepingWarm: return "flame.fill"
        case .stayingCool: return "snowflake"
        case .waterproof: return "drop.fill"
        case .formal: return "suit.fill"
        case .culturalSensitivity: return "globe"
        case .easyMovement: return "figure.flexibility"
        case .professionalImage: return "briefcase.fill"
        }
    }
}

// MARK: - Complete Context Builder
extension SceneContext {
    var contextSummary: String {
        var parts: [String] = []
        
        parts.append(occasion.rawValue)
        parts.append("with \(companion.rawValue.lowercased())")
        parts.append("in the \(timeOfDay.rawValue.lowercased())")
        
        if let weather = weather {
            parts.append("(\(weather.temperatureString), \(weather.condition.rawValue.lowercased()))")
        }
        
        return parts.joined(separator: " ")
    }
    
    var recommendationFactors: [String] {
        var factors: [String] = []
        
        factors.append("Occasion: \(occasion.description)")
        factors.append("Companion: \(companion.dressCodeAdvice)")
        factors.append("Activity: \(activityLevel.clothingAdvice)")
        factors.append("Duration: \(duration.layeringAdvice)")
        
        if let weather = weather {
            factors.append("Weather: \(weather.condition.clothingRecommendation)")
            factors.append("Temperature: \(weather.temperatureRange.layeringAdvice)")
        }
        
        for requirement in specialRequirements {
            factors.append("Requirement: \(requirement.rawValue)")
        }
        
        return factors
    }
}
