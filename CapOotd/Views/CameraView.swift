import SwiftUI
import AVFoundation

struct CameraView: View {
    @EnvironmentObject var wardrobeManager: WardrobeManager
    @EnvironmentObject var aiService: AIService
    
    @Binding var isPresented: Bool
    
    @State private var capturedImage: UIImage?
    @State private var processedImage: UIImage?
    @State private var recognitionResult: ClothingRecognitionResult?
    @State private var isProcessing = false
    @State private var showImagePicker = false
    @State private var showPhotoLibrary = false
    @State private var showItemEditor = false
    @State private var errorMessage: String?
    
    @StateObject private var imageService = ImageRecognitionService()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if let image = capturedImage {
                    // Review captured image
                    imageReviewView(image: image)
                } else {
                    // Camera capture view
                    cameraContentView
                }
                
                // Processing overlay
                if isProcessing {
                    processingOverlay
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        if capturedImage != nil {
                            capturedImage = nil
                            processedImage = nil
                            recognitionResult = nil
                        } else {
                            isPresented = false
                        }
                    }
                    .foregroundColor(.white)
                }
            }
            .sheet(isPresented: $showPhotoLibrary) {
                PhotoPicker(selectedImage: $capturedImage) { image in
                    Task {
                        await processImage(image)
                    }
                }
            }
            .sheet(isPresented: $showItemEditor) {
                if let image = processedImage ?? capturedImage,
                   let result = recognitionResult {
                    ItemEditorView(
                        image: image,
                        recognitionResult: result,
                        isPresented: $showItemEditor
                    ) { item in
                        wardrobeManager.addItem(item)
                        isPresented = false
                    }
                }
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Camera Content
    private var cameraContentView: some View {
        VStack {
            Spacer()
            
            // Placeholder for camera preview
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.darkGray))
                    .aspectRatio(3/4, contentMode: .fit)
                    .padding(.horizontal, 20)
                
                VStack(spacing: 20) {
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.6))
                    
                    Text("Point at your clothing item")
                        .font(DesignSystem.Typography.headline)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Spacer()
            
            // Camera controls
            cameraControlsView
        }
    }
    
    // MARK: - Camera Controls
    private var cameraControlsView: some View {
        HStack(spacing: 60) {
            // Photo Library Button
            Button {
                showPhotoLibrary = true
            } label: {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
            }
            
            // Capture Button
            Button {
                // In real app, this would capture from camera
                // For now, open photo library
                showPhotoLibrary = true
            } label: {
                ZStack {
                    Circle()
                        .strokeBorder(Color.white, lineWidth: 4)
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 68, height: 68)
                }
            }
            
            // Flash Toggle (placeholder)
            Button {
                // Toggle flash
            } label: {
                Image(systemName: "bolt.slash.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
            }
        }
        .padding(.bottom, 40)
    }
    
    // MARK: - Image Review View
    private func imageReviewView(image: UIImage) -> some View {
        VStack {
            // Image display
            ZStack {
                if let processed = processedImage {
                    Image(uiImage: processed)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(20)
                        .padding()
                } else {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(20)
                        .padding()
                }
                
                // Recognition result overlay
                if let result = recognitionResult {
                    VStack {
                        Spacer()
                        
                        recognitionResultCard(result)
                            .padding()
                    }
                }
            }
            
            Spacer()
            
            // Action buttons
            HStack(spacing: 30) {
                // Retake
                Button {
                    capturedImage = nil
                    processedImage = nil
                    recognitionResult = nil
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 24))
                        Text("Retake")
                            .font(DesignSystem.Typography.caption1)
                    }
                    .foregroundColor(.white)
                    .frame(width: 80)
                }
                
                // Use Photo
                Button {
                    if recognitionResult != nil {
                        showItemEditor = true
                    } else {
                        Task {
                            await processImage(image)
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: recognitionResult != nil ? "checkmark" : "wand.and.stars")
                        Text(recognitionResult != nil ? "Save" : "Analyze")
                    }
                    .font(DesignSystem.Typography.headline)
                    .foregroundColor(.black)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 16)
                    .background(Color.white)
                    .cornerRadius(30)
                }
            }
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Recognition Result Card
    private func recognitionResultCard(_ result: ClothingRecognitionResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: result.category.icon)
                    .font(.title2)
                    .foregroundColor(result.category.color)
                
                VStack(alignment: .leading) {
                    Text(result.suggestedName)
                        .font(DesignSystem.Typography.headline)
                        .foregroundColor(.white)
                    
                    Text(result.category.rawValue)
                        .font(DesignSystem.Typography.caption1)
                        .foregroundColor(.white.opacity(0.7))
                }
                
                Spacer()
                
                Text("\(Int(result.confidence * 100))%")
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.white.opacity(0.2))
                    .cornerRadius(8)
            }
            
            // Colors
            HStack(spacing: 8) {
                ForEach(result.suggestedColors, id: \.self) { color in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(color.uiColor)
                            .frame(width: 16, height: 16)
                            .overlay {
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.3), lineWidth: 1)
                            }
                        
                        Text(color.rawValue)
                            .font(DesignSystem.Typography.caption2)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
    
    // MARK: - Processing Overlay
    private var processingOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .tint(.white)
                
                Text("Analyzing clothing...")
                    .font(DesignSystem.Typography.headline)
                    .foregroundColor(.white)
                
                Text("Removing background and identifying item")
                    .font(DesignSystem.Typography.caption1)
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(40)
            .background(.ultraThinMaterial)
            .cornerRadius(20)
        }
    }
    
    // MARK: - Process Image
    private func processImage(_ image: UIImage) async {
        isProcessing = true
        
        do {
            // Remove background
            let maskedImage = try await imageService.removeBackground(from: image)
            
            await MainActor.run {
                processedImage = maskedImage
            }
            
            // Recognize clothing
            let result = try await aiService.recognizeClothing(from: image)
            
            await MainActor.run {
                recognitionResult = result
                isProcessing = false
            }
            
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
                isProcessing = false
            }
        }
    }
}

// MARK: - Item Editor View
struct ItemEditorView: View {
    let image: UIImage
    let recognitionResult: ClothingRecognitionResult
    let isPresented: Binding<Bool>
    let onSave: (ClothingItem) -> Void
    
    @State private var name: String
    @State private var category: ClothingCategory
    @State private var subcategory: ClothingSubcategory?
    @State private var selectedColors: Set<ClothingColor>
    @State private var selectedStyles: Set<ClothingStyle>
    @State private var selectedSeasons: Set<SeasonSuitability>
    @State private var warmthLevel: WarmthLevel
    @State private var brand: String = ""
    @State private var notes: String = ""
    
    init(
        image: UIImage,
        recognitionResult: ClothingRecognitionResult,
        isPresented: Binding<Bool>,
        onSave: @escaping (ClothingItem) -> Void
    ) {
        self.image = image
        self.recognitionResult = recognitionResult
        self.isPresented = isPresented
        self.onSave = onSave
        
        _name = State(initialValue: recognitionResult.suggestedName)
        _category = State(initialValue: recognitionResult.category)
        _subcategory = State(initialValue: recognitionResult.subcategory)
        _selectedColors = State(initialValue: Set(recognitionResult.suggestedColors))
        _selectedStyles = State(initialValue: [.casual])
        _selectedSeasons = State(initialValue: [.allSeason])
        _warmthLevel = State(initialValue: recognitionResult.warmthLevel)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                // Image Preview
                Section {
                    HStack {
                        Spacer()
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 200)
                            .cornerRadius(12)
                        Spacer()
                    }
                }
                .listRowBackground(Color.clear)
                
                // Basic Info
                Section("Basic Info") {
                    TextField("Name", text: $name)
                    
                    Picker("Category", selection: $category) {
                        ForEach(ClothingCategory.allCases) { cat in
                            Label(cat.rawValue, systemImage: cat.icon)
                                .tag(cat)
                        }
                    }
                    
                    TextField("Brand (optional)", text: $brand)
                }
                
                // Colors
                Section("Colors") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(ClothingColor.allCases, id: \.self) { color in
                                ColorSelectionButton(
                                    color: color,
                                    isSelected: selectedColors.contains(color)
                                ) {
                                    if selectedColors.contains(color) {
                                        selectedColors.remove(color)
                                    } else {
                                        selectedColors.insert(color)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                // Style
                Section("Style") {
                    FlowLayout(spacing: 8) {
                        ForEach(ClothingStyle.allCases, id: \.self) { style in
                            ToggleChip(
                                title: style.rawValue,
                                isSelected: selectedStyles.contains(style)
                            ) {
                                if selectedStyles.contains(style) {
                                    selectedStyles.remove(style)
                                } else {
                                    selectedStyles.insert(style)
                                }
                            }
                        }
                    }
                }
                
                // Season & Warmth
                Section("Season & Warmth") {
                    Picker("Warmth Level", selection: $warmthLevel) {
                        ForEach(WarmthLevel.allCases, id: \.self) { level in
                            Text(level.description).tag(level)
                        }
                    }
                    
                    FlowLayout(spacing: 8) {
                        ForEach(SeasonSuitability.allCases, id: \.self) { season in
                            ToggleChip(
                                title: season.rawValue,
                                isSelected: selectedSeasons.contains(season)
                            ) {
                                if selectedSeasons.contains(season) {
                                    selectedSeasons.remove(season)
                                } else {
                                    selectedSeasons.insert(season)
                                }
                            }
                        }
                    }
                }
                
                // Notes
                Section("Notes (optional)") {
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented.wrappedValue = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveItem()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty || selectedColors.isEmpty)
                }
            }
        }
    }
    
    private func saveItem() {
        let item = ClothingItem(
            name: name,
            category: category,
            subcategory: subcategory,
            colors: Array(selectedColors),
            styles: Array(selectedStyles),
            seasons: Array(selectedSeasons),
            warmthLevel: warmthLevel,
            brand: brand.isEmpty ? nil : brand,
            notes: notes.isEmpty ? nil : notes,
            imageData: image.jpegData(compressionQuality: 0.8),
            maskedImageData: image.jpegData(compressionQuality: 0.8)
        )
        
        onSave(item)
        isPresented.wrappedValue = false
    }
}

// MARK: - Color Selection Button
struct ColorSelectionButton: View {
    let color: ClothingColor
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Circle()
                    .fill(color.uiColor)
                    .frame(width: 40, height: 40)
                    .overlay {
                        Circle()
                            .strokeBorder(isSelected ? Color.accentColor : Color.gray.opacity(0.3), lineWidth: isSelected ? 3 : 1)
                    }
                    .overlay {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.caption.bold())
                                .foregroundColor(color == .white || color == .cream || color == .beige || color == .yellow ? .black : .white)
                        }
                    }
                
                Text(color.rawValue)
                    .font(.caption2)
                    .foregroundColor(isSelected ? .accentColor : .secondary)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toggle Chip
struct ToggleChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DesignSystem.Typography.caption1)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.tertiarySystemFill))
                .cornerRadius(20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.width ?? 0, subviews: subviews, spacing: spacing)
        return CGSize(width: proposal.width ?? 0, height: result.height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            let point = result.points[index]
            subview.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var points: [CGPoint] = []
        var height: CGFloat = 0
        
        init(in width: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > width && x > 0 {
                    x = 0
                    y += rowHeight + spacing
                    rowHeight = 0
                }
                
                points.append(CGPoint(x: x, y: y))
                x += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
            
            height = y + rowHeight
        }
    }
}

#Preview {
    CameraView(isPresented: .constant(true))
        .environmentObject(WardrobeManager())
        .environmentObject(AIService())
}
