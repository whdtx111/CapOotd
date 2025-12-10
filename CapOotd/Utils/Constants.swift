import Foundation
import SwiftUI

// MARK: - App Constants
enum AppConstants {
    static let appName = "CapOotd"
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    static let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    
    // Storage Keys
    enum StorageKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let wardrobeItems = "wardrobeItems"
        static let savedOutfits = "savedOutfits"
        static let userPreferences = "userPreferences"
        static let lastWeatherUpdate = "lastWeatherUpdate"
        static let cachedWeather = "cachedWeather"
    }
    
    // API Configuration
    enum API {
        static let openAIBaseURL = "https://api.openai.com/v1"
        static let anthropicBaseURL = "https://api.anthropic.com/v1"
        static let googleAIBaseURL = "https://generativelanguage.googleapis.com/v1"
        
        // Weather API (Open-Meteo - free, no API key needed)
        static let weatherBaseURL = "https://api.open-meteo.com/v1"
        
        static let requestTimeout: TimeInterval = 30
        static let maxRetries = 3
    }
    
    // Image Processing
    enum Image {
        static let maxImageSize: CGFloat = 1024
        static let compressionQuality: CGFloat = 0.8
        static let thumbnailSize = CGSize(width: 200, height: 200)
        static let previewSize = CGSize(width: 400, height: 600)
    }
    
    // UI Constants
    enum UI {
        static let cornerRadius: CGFloat = 16
        static let smallCornerRadius: CGFloat = 8
        static let largeCornerRadius: CGFloat = 24
        
        static let standardPadding: CGFloat = 16
        static let smallPadding: CGFloat = 8
        static let largePadding: CGFloat = 24
        
        static let iconSize: CGFloat = 24
        static let smallIconSize: CGFloat = 16
        static let largeIconSize: CGFloat = 32
        
        static let cardHeight: CGFloat = 200
        static let buttonHeight: CGFloat = 50
        
        static let animationDuration: Double = 0.3
        static let springResponse: Double = 0.5
        static let springDamping: Double = 0.7
    }
    
    // Grid Layout
    enum Grid {
        static let columnsPortrait = 2
        static let columnsLandscape = 4
        static let spacing: CGFloat = 12
    }
    
    // Limits
    enum Limits {
        static let maxWardrobeItems = 500
        static let maxOutfits = 100
        static let maxTagsPerItem = 10
        static let maxRecommendations = 5
        static let maxSearchResults = 50
    }
}

// MARK: - Design System
enum DesignSystem {
    // Typography
    enum Typography {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title1 = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 17, weight: .regular, design: .rounded)
        static let callout = Font.system(size: 16, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let footnote = Font.system(size: 13, weight: .regular, design: .rounded)
        static let caption1 = Font.system(size: 12, weight: .regular, design: .rounded)
        static let caption2 = Font.system(size: 11, weight: .regular, design: .rounded)
    }
    
    // Colors
    enum Colors {
        static let primary = Color.accentColor
        static let secondary = Color.secondary
        static let background = Color(.systemBackground)
        static let secondaryBackground = Color(.secondarySystemBackground)
        static let tertiaryBackground = Color(.tertiarySystemBackground)
        static let groupedBackground = Color(.systemGroupedBackground)
        
        static let label = Color(.label)
        static let secondaryLabel = Color(.secondaryLabel)
        static let tertiaryLabel = Color(.tertiaryLabel)
        
        static let success = Color.green
        static let warning = Color.orange
        static let error = Color.red
        static let info = Color.blue
    }
    
    // Shadows
    enum Shadows {
        static let small = Shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        static let medium = Shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        static let large = Shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 8)
    }
}

// MARK: - Shadow Helper
struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

extension View {
    func shadow(_ shadow: Shadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, x: shadow.x, y: shadow.y)
    }
}

// MARK: - App Info
enum AppInfo {
    static let supportEmail = "support@capootd.app"
    static let websiteURL = URL(string: "https://capootd.app")!
    static let privacyPolicyURL = URL(string: "https://capootd.app/privacy")!
    static let termsOfServiceURL = URL(string: "https://capootd.app/terms")!
    static let appStoreURL = URL(string: "https://apps.apple.com/app/capootd")!
    
    static let githubURL = URL(string: "https://github.com/whdtx111/CapOotd")!
}

// MARK: - Feature Flags
enum FeatureFlags {
    static let enableAIRecommendations = true
    static let enableWeatherIntegration = true
    static let enableBackgroundRemoval = true
    static let enableOutfitPreview = true
    static let enableCloudSync = false  // Future feature
    static let enableSocialSharing = true
    static let enableAnalytics = false
}
