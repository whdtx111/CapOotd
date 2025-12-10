import Foundation
import UIKit
import Vision

// MARK: - AI Service
@MainActor
class AIService: ObservableObject {
    @Published var isProcessing = false
    @Published var lastError: String?
    
    private var currentProvider: AIProvider = .local
    private var apiKey: String = ""
    
    // MARK: - Configuration
    func configure(provider: AIProvider, apiKey: String) {
        self.currentProvider = provider
        self.apiKey = apiKey
    }
    
    // MARK: - Image Recognition
    func recognizeClothing(from image: UIImage) async throws -> ClothingRecognitionResult {
        isProcessing = true
        defer { isProcessing = false }
        
        switch currentProvider {
        case .local:
            return try await recognizeWithVision(image: image)
        case .openAI:
            return try await recognizeWithOpenAI(image: image)
        case .anthropic:
            return try await recognizeWithAnthropic(image: image)
        case .google:
            return try await recognizeWithGoogle(image: image)
        }
    }
    
    // MARK: - Local Vision Framework
    private func recognizeWithVision(image: UIImage) async throws -> ClothingRecognitionResult {
        guard let cgImage = image.cgImage else {
            throw AIError.imageProcessingFailed
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            let request = VNClassifyImageRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                
                guard let results = request.results as? [VNClassificationObservation] else {
                    continuation.resume(throwing: AIError.noResults)
                    return
                }
                
                // Filter for clothing-related classifications
                let clothingKeywords = ["shirt", "pants", "dress", "jacket", "coat", "shoe", "hat", 
                                       "bag", "accessory", "sweater", "jeans", "skirt", "boot",
                                       "sneaker", "blazer", "vest", "scarf", "watch", "glasses",
                                       "jewelry", "necklace", "bracelet", "ring", "earring"]
                
                var detectedCategory: ClothingCategory = .tops
                var detectedSubcategory: ClothingSubcategory?
                var confidence: Double = 0
                
                for result in results.prefix(10) {
                    let identifier = result.identifier.lowercased()
                    for keyword in clothingKeywords {
                        if identifier.contains(keyword) {
                            confidence = Double(result.confidence)
                            (detectedCategory, detectedSubcategory) = self.mapToClothingCategory(identifier)
                            break
                        }
                    }
                    if confidence > 0 { break }
                }
                
                // Use heuristics if no specific match found
                if confidence == 0 {
                    confidence = 0.5
                    detectedCategory = .tops
                }
                
                let result = ClothingRecognitionResult(
                    category: detectedCategory,
                    subcategory: detectedSubcategory,
                    confidence: confidence,
                    suggestedColors: self.detectDominantColors(from: image),
                    suggestedName: detectedSubcategory?.rawValue ?? detectedCategory.rawValue,
                    additionalTags: []
                )
                
                continuation.resume(returning: result)
            }
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
    
    // MARK: - OpenAI API
    private func recognizeWithOpenAI(image: UIImage) async throws -> ClothingRecognitionResult {
        guard !apiKey.isEmpty else {
            throw AIError.missingAPIKey
        }
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw AIError.imageProcessingFailed
        }
        
        let base64Image = imageData.base64EncodedString()
        
        let requestBody: [String: Any] = [
            "model": "gpt-4o",
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "text",
                            "text": """
                            Analyze this clothing item image and respond in JSON format with:
                            {
                                "category": "one of: Tops, Bottoms, Outerwear, Dresses, Shoes, Accessories, Bags, Hats, Jewelry, Scarves",
                                "subcategory": "specific type like T-Shirt, Jeans, Sneakers, etc.",
                                "colors": ["array of colors detected"],
                                "style": "one of: Casual, Formal, Sporty, Elegant, Streetwear, Bohemian, Minimalist, Vintage, Preppy, Romantic",
                                "warmth": 1-5 (1=very light, 5=very warm),
                                "suggested_name": "a descriptive name for this item",
                                "tags": ["relevant tags"]
                            }
                            """
                        ],
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64Image)"
                            ]
                        ]
                    ]
                ]
            ],
            "max_tokens": 500
        ]
        
        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw AIError.apiError("API request failed")
        }
        
        return try parseOpenAIResponse(data)
    }
    
    // MARK: - Anthropic API
    private func recognizeWithAnthropic(image: UIImage) async throws -> ClothingRecognitionResult {
        guard !apiKey.isEmpty else {
            throw AIError.missingAPIKey
        }
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw AIError.imageProcessingFailed
        }
        
        let base64Image = imageData.base64EncodedString()
        
        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-latest",
            "max_tokens": 500,
            "messages": [
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "image",
                            "source": [
                                "type": "base64",
                                "media_type": "image/jpeg",
                                "data": base64Image
                            ]
                        ],
                        [
                            "type": "text",
                            "text": """
                            Analyze this clothing item and respond ONLY with JSON:
                            {
                                "category": "Tops/Bottoms/Outerwear/Dresses/Shoes/Accessories/Bags/Hats/Jewelry/Scarves",
                                "subcategory": "specific type",
                                "colors": ["detected colors"],
                                "style": "Casual/Formal/Sporty/Elegant/Streetwear/Bohemian/Minimalist/Vintage/Preppy/Romantic",
                                "warmth": 1-5,
                                "suggested_name": "descriptive name",
                                "tags": ["tags"]
                            }
                            """
                        ]
                    ]
                ]
            ]
        ]
        
        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw AIError.apiError("API request failed")
        }
        
        return try parseAnthropicResponse(data)
    }
    
    // MARK: - Google AI API
    private func recognizeWithGoogle(image: UIImage) async throws -> ClothingRecognitionResult {
        guard !apiKey.isEmpty else {
            throw AIError.missingAPIKey
        }
        
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw AIError.imageProcessingFailed
        }
        
        let base64Image = imageData.base64EncodedString()
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": """
                            Analyze this clothing item and respond ONLY with JSON:
                            {
                                "category": "Tops/Bottoms/Outerwear/Dresses/Shoes/Accessories/Bags/Hats/Jewelry/Scarves",
                                "subcategory": "specific type",
                                "colors": ["detected colors"],
                                "style": "style type",
                                "warmth": 1-5,
                                "suggested_name": "descriptive name",
                                "tags": ["tags"]
                            }
                            """],
                        ["inline_data": [
                            "mime_type": "image/jpeg",
                            "data": base64Image
                        ]]
                    ]
                ]
            ]
        ]
        
        let urlString = "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent?key=\(apiKey)"
        var request = URLRequest(url: URL(string: urlString)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw AIError.apiError("API request failed")
        }
        
        return try parseGoogleResponse(data)
    }
    
    // MARK: - Response Parsing
    private func parseOpenAIResponse(_ data: Data) throws -> ClothingRecognitionResult {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let choices = json?["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIError.parsingFailed
        }
        
        return try parseJSONContent(content)
    }
    
    private func parseAnthropicResponse(_ data: Data) throws -> ClothingRecognitionResult {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let content = json?["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            throw AIError.parsingFailed
        }
        
        return try parseJSONContent(text)
    }
    
    private func parseGoogleResponse(_ data: Data) throws -> ClothingRecognitionResult {
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let candidates = json?["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let text = parts.first?["text"] as? String else {
            throw AIError.parsingFailed
        }
        
        return try parseJSONContent(text)
    }
    
    private func parseJSONContent(_ content: String) throws -> ClothingRecognitionResult {
        // Extract JSON from content (it might be wrapped in markdown)
        var jsonString = content
        if let startIndex = content.range(of: "{"),
           let endIndex = content.range(of: "}", options: .backwards) {
            jsonString = String(content[startIndex.lowerBound...endIndex.upperBound])
        }
        
        guard let jsonData = jsonString.data(using: .utf8),
              let parsed = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
            throw AIError.parsingFailed
        }
        
        let categoryString = parsed["category"] as? String ?? "Tops"
        let category = ClothingCategory(rawValue: categoryString) ?? .tops
        
        let subcategoryString = parsed["subcategory"] as? String
        let subcategory = subcategoryString.flatMap { ClothingSubcategory(rawValue: $0) }
        
        let colorStrings = parsed["colors"] as? [String] ?? []
        let colors = colorStrings.compactMap { ClothingColor(rawValue: $0.capitalized) }
        
        let warmth = parsed["warmth"] as? Int ?? 3
        let warmthLevel = WarmthLevel(rawValue: min(max(warmth, 1), 5)) ?? .moderate
        
        let suggestedName = parsed["suggested_name"] as? String ?? category.rawValue
        let tags = parsed["tags"] as? [String] ?? []
        
        return ClothingRecognitionResult(
            category: category,
            subcategory: subcategory,
            confidence: 0.9,
            suggestedColors: colors.isEmpty ? [.black] : colors,
            suggestedName: suggestedName,
            additionalTags: tags,
            warmthLevel: warmthLevel
        )
    }
    
    // MARK: - Helper Methods
    private func mapToClothingCategory(_ identifier: String) -> (ClothingCategory, ClothingSubcategory?) {
        let lowercased = identifier.lowercased()
        
        if lowercased.contains("shirt") || lowercased.contains("tshirt") {
            return (.tops, .tshirt)
        } else if lowercased.contains("sweater") {
            return (.tops, .sweater)
        } else if lowercased.contains("hoodie") {
            return (.tops, .hoodie)
        } else if lowercased.contains("jeans") {
            return (.bottoms, .jeans)
        } else if lowercased.contains("pants") || lowercased.contains("trousers") {
            return (.bottoms, .trousers)
        } else if lowercased.contains("shorts") {
            return (.bottoms, .shorts)
        } else if lowercased.contains("skirt") {
            return (.bottoms, .skirt)
        } else if lowercased.contains("jacket") {
            return (.outerwear, .jacket)
        } else if lowercased.contains("coat") {
            return (.outerwear, .coat)
        } else if lowercased.contains("dress") {
            return (.dresses, .casualDress)
        } else if lowercased.contains("sneaker") {
            return (.shoes, .sneakers)
        } else if lowercased.contains("boot") {
            return (.shoes, .boots)
        } else if lowercased.contains("shoe") {
            return (.shoes, .sneakers)
        } else if lowercased.contains("hat") || lowercased.contains("cap") {
            return (.hats, .cap)
        } else if lowercased.contains("bag") || lowercased.contains("backpack") {
            return (.bags, .backpack)
        } else if lowercased.contains("watch") || lowercased.contains("glasses") {
            return (.accessories, .sunglasses)
        } else if lowercased.contains("necklace") || lowercased.contains("jewelry") {
            return (.jewelry, .necklace)
        } else if lowercased.contains("scarf") {
            return (.scarves, .scarf)
        }
        
        return (.tops, nil)
    }
    
    private func detectDominantColors(from image: UIImage) -> [ClothingColor] {
        // Simplified color detection
        // In production, use Core Image or Vision for proper color analysis
        return [.black, .white]
    }
    
    // MARK: - Outfit Recommendation
    func generateOutfitRecommendation(
        context: SceneContext,
        wardrobe: [ClothingItem]
    ) async throws -> String {
        if currentProvider == .local {
            return generateLocalRecommendation(context: context, wardrobe: wardrobe)
        }
        
        guard !apiKey.isEmpty else {
            throw AIError.missingAPIKey
        }
        
        let prompt = buildRecommendationPrompt(context: context, wardrobe: wardrobe)
        
        switch currentProvider {
        case .openAI:
            return try await callOpenAIText(prompt: prompt)
        case .anthropic:
            return try await callAnthropicText(prompt: prompt)
        case .google:
            return try await callGoogleText(prompt: prompt)
        case .local:
            return generateLocalRecommendation(context: context, wardrobe: wardrobe)
        }
    }
    
    private func buildRecommendationPrompt(context: SceneContext, wardrobe: [ClothingItem]) -> String {
        let wardrobeDescription = wardrobe.map { item in
            "\(item.id.uuidString.prefix(8)): \(item.name) (\(item.category.rawValue), \(item.colors.map(\.rawValue).joined(separator: "/")))"
        }.joined(separator: "\n")
        
        return """
        Based on the following context and available wardrobe, recommend an outfit:
        
        CONTEXT:
        - Occasion: \(context.occasion.rawValue)
        - Companion: \(context.companion.rawValue)
        - Time: \(context.timeOfDay.rawValue)
        - Activity Level: \(context.activityLevel.rawValue)
        - Indoor/Outdoor: \(context.indoorOutdoor.rawValue)
        - Duration: \(context.duration.rawValue)
        \(context.weather.map { "- Weather: \($0.temperatureString), \($0.condition.rawValue)" } ?? "")
        
        AVAILABLE ITEMS:
        \(wardrobeDescription)
        
        Respond with JSON:
        {
            "recommended_items": ["item_ids"],
            "reasoning": "explanation",
            "styling_tips": ["tips"],
            "alternatives": ["alternative_item_ids"]
        }
        """
    }
    
    private func callOpenAIText(prompt: String) async throws -> String {
        let requestBody: [String: Any] = [
            "model": "gpt-4o",
            "messages": [["role": "user", "content": prompt]],
            "max_tokens": 500
        ]
        
        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/chat/completions")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        guard let choices = json?["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw AIError.parsingFailed
        }
        
        return content
    }
    
    private func callAnthropicText(prompt: String) async throws -> String {
        let requestBody: [String: Any] = [
            "model": "claude-3-5-sonnet-latest",
            "max_tokens": 500,
            "messages": [["role": "user", "content": prompt]]
        ]
        
        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        guard let content = json?["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            throw AIError.parsingFailed
        }
        
        return text
    }
    
    private func callGoogleText(prompt: String) async throws -> String {
        let requestBody: [String: Any] = [
            "contents": [["parts": [["text": prompt]]]]
        ]
        
        let urlString = "https://generativelanguage.googleapis.com/v1/models/gemini-1.5-flash:generateContent?key=\(apiKey)"
        var request = URLRequest(url: URL(string: urlString)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        guard let candidates = json?["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]],
              let text = parts.first?["text"] as? String else {
            throw AIError.parsingFailed
        }
        
        return text
    }
    
    private func generateLocalRecommendation(context: SceneContext, wardrobe: [ClothingItem]) -> String {
        // Simple rule-based recommendation for offline use
        var recommendations: [String] = []
        
        // Temperature-based filtering
        let requiredWarmth = context.weather?.temperatureRange.recommendedWarmthLevel ?? .moderate
        
        for item in wardrobe {
            if item.warmthLevel == requiredWarmth || item.warmthLevel.rawValue == requiredWarmth.rawValue + 1 {
                recommendations.append(item.id.uuidString)
            }
        }
        
        return """
        {
            "recommended_items": \(recommendations.prefix(5).map { "\"\($0)\"" }),
            "reasoning": "Based on the \(context.occasion.rawValue) occasion and current weather conditions",
            "styling_tips": ["Layer appropriately", "Consider the dress code"],
            "alternatives": []
        }
        """
    }
}

// MARK: - Recognition Result
struct ClothingRecognitionResult {
    let category: ClothingCategory
    let subcategory: ClothingSubcategory?
    let confidence: Double
    let suggestedColors: [ClothingColor]
    let suggestedName: String
    let additionalTags: [String]
    var warmthLevel: WarmthLevel = .moderate
}

// MARK: - AI Errors
enum AIError: Error, LocalizedError {
    case imageProcessingFailed
    case missingAPIKey
    case apiError(String)
    case parsingFailed
    case noResults
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .imageProcessingFailed: return "Failed to process the image"
        case .missingAPIKey: return "API key is required for this provider"
        case .apiError(let message): return "API Error: \(message)"
        case .parsingFailed: return "Failed to parse AI response"
        case .noResults: return "No results from image analysis"
        case .networkError: return "Network connection error"
        }
    }
}
