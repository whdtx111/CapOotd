import Foundation
import CoreLocation
import WeatherKit

// MARK: - Weather Service
@MainActor
class WeatherService: ObservableObject {
    @Published var currentWeather: WeatherData?
    @Published var hourlyForecast: [HourlyForecast] = []
    @Published var dailyForecast: [DailyForecast] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let weatherService = WeatherKit.WeatherService.shared
    
    // MARK: - Fetch Weather
    func fetchWeather(for location: CLLocation) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let weather = try await weatherService.weather(for: location)
            
            // Current weather
            let current = weather.currentWeather
            currentWeather = WeatherData(
                temperature: current.temperature.value,
                feelsLike: current.apparentTemperature.value,
                humidity: current.humidity * 100,
                windSpeed: current.wind.speed.value,
                condition: mapCondition(current.condition),
                uvIndex: current.uvIndex.value,
                precipitation: 0,
                location: await getLocationName(from: location),
                sunrise: weather.dailyForecast.first?.sun.sunrise,
                sunset: weather.dailyForecast.first?.sun.sunset
            )
            
            // Hourly forecast
            hourlyForecast = weather.hourlyForecast.prefix(24).map { hour in
                HourlyForecast(
                    hour: hour.date,
                    temperature: hour.temperature.value,
                    condition: mapCondition(hour.condition),
                    precipitation: hour.precipitationChance * 100
                )
            }
            
            // Daily forecast
            dailyForecast = weather.dailyForecast.prefix(7).map { day in
                DailyForecast(
                    date: day.date,
                    highTemp: day.highTemperature.value,
                    lowTemp: day.lowTemperature.value,
                    condition: mapCondition(day.condition),
                    precipitation: day.precipitationChance * 100,
                    humidity: 0
                )
            }
            
        } catch {
            // Use mock data if WeatherKit fails
            await useMockWeather(for: location)
        }
        
        isLoading = false
    }
    
    // MARK: - Map Condition
    private func mapCondition(_ condition: WeatherCondition) -> CapOotd.WeatherCondition {
        switch condition {
        case .clear, .mostlyClear:
            return .sunny
        case .partlyCloudy:
            return .partlyCloudy
        case .cloudy, .mostlyCloudy:
            return .cloudy
        case .rain, .drizzle, .heavyRain:
            return .rainy
        case .thunderstorms, .tropicalStorm:
            return .stormy
        case .snow, .flurries, .heavySnow, .blizzard:
            return .snowy
        case .windy, .breezy:
            return .windy
        case .foggy, .haze, .smoky:
            return .foggy
        case .hail, .sleet, .freezingRain, .freezingDrizzle:
            return .hail
        default:
            return .partlyCloudy
        }
    }
    
    // MARK: - Get Location Name
    private func getLocationName(from location: CLLocation) async -> String {
        let geocoder = CLGeocoder()
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let placemark = placemarks.first {
                return placemark.locality ?? placemark.administrativeArea ?? "Unknown"
            }
        } catch {
            print("Geocoding error: \(error)")
        }
        return "Current Location"
    }
    
    // MARK: - Mock Weather
    private func useMockWeather(for location: CLLocation) async {
        let locationName = await getLocationName(from: location)
        
        // Generate realistic mock data based on location and time
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: Date())
        let month = calendar.component(.month, from: Date())
        
        // Temperature varies by time and season
        var baseTemp: Double = 25
        if month >= 11 || month <= 2 {
            baseTemp = 15  // Winter
        } else if month >= 5 && month <= 8 {
            baseTemp = 30  // Summer
        }
        
        // Time adjustment
        if hour < 6 || hour > 20 {
            baseTemp -= 5
        } else if hour >= 12 && hour <= 16 {
            baseTemp += 3
        }
        
        currentWeather = WeatherData(
            temperature: baseTemp,
            feelsLike: baseTemp + 2,
            humidity: 65,
            windSpeed: 10,
            condition: hour > 6 && hour < 18 ? .partlyCloudy : .cloudy,
            uvIndex: hour > 6 && hour < 18 ? 5 : 0,
            precipitation: 0,
            location: locationName,
            sunrise: calendar.date(bySettingHour: 6, minute: 30, second: 0, of: Date()),
            sunset: calendar.date(bySettingHour: 18, minute: 30, second: 0, of: Date())
        )
        
        // Generate hourly forecast
        hourlyForecast = (0..<24).map { offset in
            let date = calendar.date(byAdding: .hour, value: offset, to: Date()) ?? Date()
            let hourOfDay = calendar.component(.hour, from: date)
            let tempVariation = Double.random(in: -3...3)
            let hourTemp = baseTemp + tempVariation + (hourOfDay >= 10 && hourOfDay <= 16 ? 3 : -2)
            
            return HourlyForecast(
                hour: date,
                temperature: hourTemp,
                condition: hourOfDay > 6 && hourOfDay < 18 ? .partlyCloudy : .cloudy,
                precipitation: Double.random(in: 0...30)
            )
        }
        
        // Generate daily forecast
        dailyForecast = (0..<7).map { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: Date()) ?? Date()
            let highTemp = baseTemp + Double.random(in: 2...5)
            let lowTemp = baseTemp - Double.random(in: 3...8)
            
            return DailyForecast(
                date: date,
                highTemp: highTemp,
                lowTemp: lowTemp,
                condition: [.sunny, .partlyCloudy, .cloudy, .rainy].randomElement() ?? .partlyCloudy,
                precipitation: Double.random(in: 0...50),
                humidity: Double.random(in: 50...80)
            )
        }
    }
    
    // MARK: - Clothing Recommendation
    func getClothingRecommendation() -> String {
        guard let weather = currentWeather else {
            return "Add your location to get weather-based recommendations"
        }
        
        var recommendations: [String] = []
        
        // Temperature-based
        switch weather.temperatureRange {
        case .freezing, .cold:
            recommendations.append("Heavy winter coat and layers")
            recommendations.append("Warm boots and thick socks")
            recommendations.append("Hat, gloves, and scarf")
        case .cool:
            recommendations.append("Light jacket or sweater")
            recommendations.append("Long pants")
            recommendations.append("Closed-toe shoes")
        case .mild:
            recommendations.append("Light layers")
            recommendations.append("Comfortable jeans or chinos")
        case .warm:
            recommendations.append("Breathable fabrics")
            recommendations.append("Light colors")
        case .hot, .veryHot:
            recommendations.append("Light, loose-fitting clothes")
            recommendations.append("Shorts or light dress")
            recommendations.append("Sandals or breathable sneakers")
        }
        
        // Weather condition adjustments
        if weather.isRainy {
            recommendations.append("Waterproof jacket or umbrella")
            recommendations.append("Water-resistant shoes")
        }
        
        if weather.isSnowy {
            recommendations.append("Waterproof, insulated boots")
            recommendations.append("Water-resistant outer layer")
        }
        
        if weather.needsUVProtection {
            recommendations.append("Sunglasses and sun hat")
            recommendations.append("Light, covering fabrics")
        }
        
        if weather.windSpeed > 30 {
            recommendations.append("Windbreaker or fitted jacket")
            recommendations.append("Secure accessories")
        }
        
        return recommendations.joined(separator: "\n• ")
    }
}

// MARK: - Weather Extensions
extension WeatherService {
    func shouldBringUmbrella() -> Bool {
        guard let weather = currentWeather else { return false }
        return weather.isRainy || hourlyForecast.prefix(12).contains { $0.precipitation > 50 }
    }
    
    func expectedTemperatureRange() -> (min: Double, max: Double)? {
        guard !hourlyForecast.isEmpty else { return nil }
        let temps = hourlyForecast.prefix(12).map(\.temperature)
        return (temps.min() ?? 0, temps.max() ?? 0)
    }
    
    func willConditionChange(in hours: Int) -> Bool {
        guard let current = currentWeather,
              hourlyForecast.count > hours else { return false }
        return hourlyForecast[hours].condition != current.condition
    }
}
