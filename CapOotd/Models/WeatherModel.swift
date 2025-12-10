import Foundation
import SwiftUI

// MARK: - Weather Condition
enum WeatherCondition: String, Codable {
    case sunny = "Sunny"
    case partlyCloudy = "Partly Cloudy"
    case cloudy = "Cloudy"
    case rainy = "Rainy"
    case stormy = "Stormy"
    case snowy = "Snowy"
    case windy = "Windy"
    case foggy = "Foggy"
    case hail = "Hail"
    
    var icon: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .stormy: return "cloud.bolt.rain.fill"
        case .snowy: return "cloud.snow.fill"
        case .windy: return "wind"
        case .foggy: return "cloud.fog.fill"
        case .hail: return "cloud.hail.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .sunny: return .yellow
        case .partlyCloudy: return .orange
        case .cloudy: return .gray
        case .rainy: return .blue
        case .stormy: return .purple
        case .snowy: return .cyan
        case .windy: return .teal
        case .foggy: return .secondary
        case .hail: return .indigo
        }
    }
    
    var clothingRecommendation: String {
        switch self {
        case .sunny: return "Light, breathable clothing with sun protection"
        case .partlyCloudy: return "Comfortable layers, bring a light jacket"
        case .cloudy: return "Comfortable clothing, consider bringing a jacket"
        case .rainy: return "Waterproof jacket, umbrella-friendly outfit"
        case .stormy: return "Waterproof gear, avoid loose clothing"
        case .snowy: return "Warm layers, waterproof boots, insulated jacket"
        case .windy: return "Windbreaker, secure accessories"
        case .foggy: return "Bright colors for visibility, layers"
        case .hail: return "Protective outerwear, avoid being outdoors"
        }
    }
}

// MARK: - Temperature Range
enum TemperatureRange: String, Codable {
    case freezing = "Freezing"      // Below 0°C
    case cold = "Cold"              // 0-10°C
    case cool = "Cool"              // 10-15°C
    case mild = "Mild"              // 15-20°C
    case warm = "Warm"              // 20-25°C
    case hot = "Hot"                // 25-30°C
    case veryHot = "Very Hot"       // Above 30°C
    
    static func from(celsius: Double) -> TemperatureRange {
        switch celsius {
        case ..<0: return .freezing
        case 0..<10: return .cold
        case 10..<15: return .cool
        case 15..<20: return .mild
        case 20..<25: return .warm
        case 25..<30: return .hot
        default: return .veryHot
        }
    }
    
    var recommendedWarmthLevel: WarmthLevel {
        switch self {
        case .freezing, .cold: return .veryWarm
        case .cool: return .warm
        case .mild: return .moderate
        case .warm: return .cool
        case .hot, .veryHot: return .veryCool
        }
    }
    
    var layeringAdvice: String {
        switch self {
        case .freezing: return "Heavy layering recommended: base layer, mid layer, and insulated outer layer"
        case .cold: return "Multiple layers recommended: thermal base, sweater, and warm jacket"
        case .cool: return "Light layering: long sleeves with a jacket"
        case .mild: return "Single layer with optional light jacket"
        case .warm: return "Light, breathable single layer"
        case .hot, .veryHot: return "Minimal, loose-fitting, breathable clothing"
        }
    }
}

// MARK: - Weather Data
struct WeatherData: Codable, Identifiable {
    let id: UUID
    let temperature: Double         // Celsius
    let feelsLike: Double          // Apparent temperature
    let humidity: Double           // Percentage
    let windSpeed: Double          // km/h
    let condition: WeatherCondition
    let uvIndex: Int
    let precipitation: Double      // mm
    let timestamp: Date
    let location: String
    let sunrise: Date?
    let sunset: Date?
    
    init(
        id: UUID = UUID(),
        temperature: Double,
        feelsLike: Double,
        humidity: Double,
        windSpeed: Double,
        condition: WeatherCondition,
        uvIndex: Int,
        precipitation: Double,
        timestamp: Date = Date(),
        location: String,
        sunrise: Date? = nil,
        sunset: Date? = nil
    ) {
        self.id = id
        self.temperature = temperature
        self.feelsLike = feelsLike
        self.humidity = humidity
        self.windSpeed = windSpeed
        self.condition = condition
        self.uvIndex = uvIndex
        self.precipitation = precipitation
        self.timestamp = timestamp
        self.location = location
        self.sunrise = sunrise
        self.sunset = sunset
    }
    
    var temperatureRange: TemperatureRange {
        TemperatureRange.from(celsius: feelsLike)
    }
    
    var temperatureString: String {
        String(format: "%.0f°C", temperature)
    }
    
    var feelsLikeString: String {
        String(format: "Feels like %.0f°C", feelsLike)
    }
    
    var isRainy: Bool {
        condition == .rainy || condition == .stormy
    }
    
    var isSnowy: Bool {
        condition == .snowy || condition == .hail
    }
    
    var needsUVProtection: Bool {
        uvIndex >= 6
    }
    
    var windDescription: String {
        switch windSpeed {
        case ..<10: return "Calm"
        case 10..<20: return "Light breeze"
        case 20..<40: return "Moderate wind"
        case 40..<60: return "Strong wind"
        default: return "Very windy"
        }
    }
}

// MARK: - Hourly Forecast
struct HourlyForecast: Codable, Identifiable {
    let id: UUID
    let hour: Date
    let temperature: Double
    let condition: WeatherCondition
    let precipitation: Double
    
    init(
        id: UUID = UUID(),
        hour: Date,
        temperature: Double,
        condition: WeatherCondition,
        precipitation: Double
    ) {
        self.id = id
        self.hour = hour
        self.temperature = temperature
        self.condition = condition
        self.precipitation = precipitation
    }
}

// MARK: - Daily Forecast
struct DailyForecast: Codable, Identifiable {
    let id: UUID
    let date: Date
    let highTemp: Double
    let lowTemp: Double
    let condition: WeatherCondition
    let precipitation: Double
    let humidity: Double
    
    init(
        id: UUID = UUID(),
        date: Date,
        highTemp: Double,
        lowTemp: Double,
        condition: WeatherCondition,
        precipitation: Double,
        humidity: Double
    ) {
        self.id = id
        self.date = date
        self.highTemp = highTemp
        self.lowTemp = lowTemp
        self.condition = condition
        self.precipitation = precipitation
        self.humidity = humidity
    }
    
    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
    
    var shortDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}

// MARK: - Sample Weather Data
extension WeatherData {
    static let sample = WeatherData(
        temperature: 22,
        feelsLike: 24,
        humidity: 65,
        windSpeed: 15,
        condition: .partlyCloudy,
        uvIndex: 5,
        precipitation: 0,
        location: "Singapore",
        sunrise: Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()),
        sunset: Calendar.current.date(bySettingHour: 19, minute: 15, second: 0, of: Date())
    )
}
