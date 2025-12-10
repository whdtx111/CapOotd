import SwiftUI

struct WeatherCard: View {
    let weather: WeatherData?
    var style: CardStyle = .standard
    
    enum CardStyle {
        case standard
        case compact
        case detailed
    }
    
    var body: some View {
        if let weather = weather {
            switch style {
            case .standard:
                standardCard(weather)
            case .compact:
                compactCard(weather)
            case .detailed:
                detailedCard(weather)
            }
        } else {
            loadingCard
        }
    }
    
    // MARK: - Standard Card
    private func standardCard(_ weather: WeatherData) -> some View {
        HStack(spacing: 16) {
            // Weather Icon
            ZStack {
                Circle()
                    .fill(weather.condition.color.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: weather.condition.icon)
                    .font(.system(size: 28))
                    .foregroundColor(weather.condition.color)
            }
            
            // Temperature
            VStack(alignment: .leading, spacing: 4) {
                Text(weather.temperatureString)
                    .font(DesignSystem.Typography.title1)
                
                Text(weather.feelsLikeString)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Condition & Location
            VStack(alignment: .trailing, spacing: 4) {
                Text(weather.condition.rawValue)
                    .font(DesignSystem.Typography.callout)
                    .foregroundColor(.primary)
                
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption2)
                    Text(weather.location)
                        .font(DesignSystem.Typography.caption1)
                }
                .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    weather.condition.color.opacity(0.15),
                    weather.condition.color.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(20)
    }
    
    // MARK: - Compact Card
    private func compactCard(_ weather: WeatherData) -> some View {
        HStack(spacing: 12) {
            Image(systemName: weather.condition.icon)
                .font(.title2)
                .foregroundColor(weather.condition.color)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(weather.temperatureString)
                    .font(DesignSystem.Typography.headline)
                
                Text(weather.condition.rawValue)
                    .font(DesignSystem.Typography.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Detailed Card
    private func detailedCard(_ weather: WeatherData) -> some View {
        VStack(spacing: 16) {
            // Main Info
            HStack(spacing: 20) {
                // Icon
                ZStack {
                    Circle()
                        .fill(weather.condition.color.opacity(0.2))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: weather.condition.icon)
                        .font(.system(size: 40))
                        .foregroundColor(weather.condition.color)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(weather.temperatureString)
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                    
                    Text(weather.feelsLikeString)
                        .font(DesignSystem.Typography.callout)
                        .foregroundColor(.secondary)
                    
                    Text(weather.condition.rawValue)
                        .font(DesignSystem.Typography.headline)
                }
                
                Spacer()
            }
            
            Divider()
            
            // Details Grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                WeatherDetailItem(
                    icon: "humidity.fill",
                    title: "Humidity",
                    value: "\(Int(weather.humidity))%"
                )
                
                WeatherDetailItem(
                    icon: "wind",
                    title: "Wind",
                    value: "\(Int(weather.windSpeed)) km/h"
                )
                
                WeatherDetailItem(
                    icon: "sun.max.fill",
                    title: "UV Index",
                    value: "\(weather.uvIndex)"
                )
            }
            
            // Clothing Recommendation
            VStack(alignment: .leading, spacing: 8) {
                Text("What to Wear")
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
                
                Text(weather.condition.clothingRecommendation)
                    .font(DesignSystem.Typography.callout)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.tertiarySystemFill))
            .cornerRadius(12)
        }
        .padding()
        .background(
            LinearGradient(
                colors: [
                    weather.condition.color.opacity(0.2),
                    weather.condition.color.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(24)
    }
    
    // MARK: - Loading Card
    private var loadingCard: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color(.tertiarySystemFill))
                .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.tertiarySystemFill))
                    .frame(width: 80, height: 24)
                
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.tertiarySystemFill))
                    .frame(width: 120, height: 16)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(20)
        .shimmer()
    }
}

// MARK: - Weather Detail Item
struct WeatherDetailItem: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
            
            Text(value)
                .font(DesignSystem.Typography.headline)
            
            Text(title)
                .font(DesignSystem.Typography.caption2)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 20) {
            WeatherCard(weather: WeatherData.sample, style: .standard)
            
            WeatherCard(weather: WeatherData.sample, style: .compact)
            
            WeatherCard(weather: WeatherData.sample, style: .detailed)
            
            WeatherCard(weather: nil)
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
