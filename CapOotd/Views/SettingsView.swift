import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @EnvironmentObject var locationManager: LocationManager
    
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @StateObject private var preferences = UserPreferences.load()
    
    @State private var showAPIKeyInput = false
    @State private var showDeleteConfirmation = false
    @State private var showExportSheet = false
    @State private var exportData: Data?
    
    var body: some View {
        NavigationStack {
            Form {
                // Profile Section
                profileSection
                
                // AI Configuration
                aiConfigSection
                
                // Preferences
                preferencesSection
                
                // Location & Weather
                locationSection
                
                // Data Management
                dataManagementSection
                
                // About
                aboutSection
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showAPIKeyInput) {
                APIKeyInputView(
                    provider: preferences.aiProvider,
                    apiKey: $preferences.apiKey
                )
            }
            .alert("Delete All Data", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    wardrobeManager.clearAllData()
                }
            } message: {
                Text("This will permanently delete all your wardrobe items and saved outfits. This action cannot be undone.")
            }
            .sheet(isPresented: $showExportSheet) {
                if let data = exportData {
                    ShareSheet(items: [data])
                }
            }
            .onChange(of: preferences.apiKey) { _, _ in
                preferences.save()
            }
        }
    }
    
    // MARK: - Profile Section
    private var profileSection: some View {
        Section {
            HStack(spacing: 16) {
                // Profile Image
                Circle()
                    .fill(Color.accentColor.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay {
                        Image(systemName: "person.fill")
                            .font(.title2)
                            .foregroundColor(.accentColor)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    TextField("Your Name", text: $preferences.userName)
                        .font(DesignSystem.Typography.headline)
                    
                    Text("\(wardrobeManager.totalItemCount) items in wardrobe")
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - AI Configuration
    private var aiConfigSection: some View {
        Section("AI Configuration") {
            // Provider Selection
            Picker("AI Provider", selection: $preferences.aiProvider) {
                ForEach(AIProvider.allCases) { provider in
                    Label(provider.rawValue, systemImage: provider.icon)
                        .tag(provider)
                }
            }
            
            // Provider Description
            Text(preferences.aiProvider.description)
                .font(DesignSystem.Typography.caption1)
                .foregroundColor(.secondary)
            
            // API Key (if needed)
            if preferences.aiProvider.requiresAPIKey {
                Button {
                    showAPIKeyInput = true
                } label: {
                    HStack {
                        Text("API Key")
                        Spacer()
                        Text(preferences.apiKey.isEmpty ? "Not Set" : "••••••••")
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .foregroundColor(.primary)
            }
        }
    }
    
    // MARK: - Preferences Section
    private var preferencesSection: some View {
        Section("Preferences") {
            // Temperature Sensitivity
            Picker("Temperature Sensitivity", selection: $preferences.temperatureSensitivity) {
                ForEach(TemperatureSensitivity.allCases, id: \.self) { sensitivity in
                    Text(sensitivity.rawValue).tag(sensitivity)
                }
            }
            
            // Units
            Toggle("Use Metric Units (°C)", isOn: $preferences.useMetricUnits)
            
            // Notifications
            Toggle("Daily Outfit Reminders", isOn: $preferences.notificationsEnabled)
            
            if preferences.notificationsEnabled {
                DatePicker(
                    "Reminder Time",
                    selection: $preferences.dailyRecommendationTime,
                    displayedComponents: .hourAndMinute
                )
            }
        }
    }
    
    // MARK: - Location Section
    private var locationSection: some View {
        Section("Location & Weather") {
            HStack {
                Text("Current Location")
                Spacer()
                Text(locationManager.locationName)
                    .foregroundColor(.secondary)
            }
            
            if locationManager.isDenied {
                Button("Enable Location in Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                .foregroundColor(.accentColor)
            } else if locationManager.needsPermission {
                Button("Enable Location") {
                    locationManager.requestPermission()
                }
                .foregroundColor(.accentColor)
            }
        }
    }
    
    // MARK: - Data Management Section
    private var dataManagementSection: some View {
        Section("Data Management") {
            // Export
            Button {
                exportData = wardrobeManager.exportWardrobe()
                showExportSheet = true
            } label: {
                Label("Export Wardrobe", systemImage: "square.and.arrow.up")
            }
            
            // Load Sample Data
            Button {
                wardrobeManager.loadSampleData()
            } label: {
                Label("Load Sample Data", systemImage: "tray.and.arrow.down")
            }
            
            // Delete All
            Button(role: .destructive) {
                showDeleteConfirmation = true
            } label: {
                Label("Delete All Data", systemImage: "trash")
            }
        }
    }
    
    // MARK: - About Section
    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text("\(AppConstants.appVersion) (\(AppConstants.buildNumber))")
                    .foregroundColor(.secondary)
            }
            
            Link(destination: AppInfo.githubURL) {
                Label("View on GitHub", systemImage: "link")
            }
            
            Link(destination: AppInfo.privacyPolicyURL) {
                Label("Privacy Policy", systemImage: "hand.raised")
            }
            
            Link(destination: AppInfo.termsOfServiceURL) {
                Label("Terms of Service", systemImage: "doc.text")
            }
            
            // Reset Onboarding
            Button {
                hasCompletedOnboarding = false
            } label: {
                Label("Show Onboarding Again", systemImage: "arrow.counterclockwise")
            }
        }
    }
}

// MARK: - API Key Input View
struct APIKeyInputView: View {
    let provider: AIProvider
    @Binding var apiKey: String
    @Environment(\.dismiss) var dismiss
    
    @State private var inputKey = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("API Key", text: $inputKey)
                        .textContentType(.password)
                        .autocapitalization(.none)
                } header: {
                    Text("Enter your \(provider.rawValue) API Key")
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your API key is stored securely on your device and is never sent to our servers.")
                        
                        Link("Get an API key", destination: URL(string: getAPIKeyURL())!)
                    }
                }
                
                Section {
                    Text("""
                    The API key enables:
                    • AI-powered clothing recognition
                    • Smart outfit recommendations
                    • Style analysis
                    """)
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.secondary)
                }
            }
            .navigationTitle("\(provider.rawValue) API Key")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        apiKey = inputKey
                        dismiss()
                    }
                    .disabled(inputKey.isEmpty)
                }
            }
            .onAppear {
                inputKey = apiKey
            }
        }
    }
    
    private func getAPIKeyURL() -> String {
        switch provider {
        case .openAI:
            return "https://platform.openai.com/api-keys"
        case .anthropic:
            return "https://console.anthropic.com/settings/keys"
        case .google:
            return "https://aistudio.google.com/app/apikey"
        case .local:
            return ""
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(WardrobeManager())
        .environmentObject(LocationManager.preview)
}
