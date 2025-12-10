import Foundation
import UIKit
import Vision
import CoreImage

// MARK: - Image Recognition Service
class ImageRecognitionService: ObservableObject {
    @Published var isProcessing = false
    
    private let context = CIContext()
    
    // MARK: - Background Removal
    func removeBackground(from image: UIImage) async throws -> UIImage {
        guard let inputImage = CIImage(image: image) else {
            throw ImageProcessingError.invalidImage
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else {
                    continuation.resume(throwing: ImageProcessingError.processingFailed)
                    return
                }
                
                // Use Vision for person/object segmentation
                let request = VNGeneratePersonSegmentationRequest()
                request.qualityLevel = .accurate
                request.outputPixelFormat = kCVPixelFormatType_OneComponent8
                
                let handler = VNImageRequestHandler(ciImage: inputImage, options: [:])
                
                do {
                    try handler.perform([request])
                    
                    guard let result = request.results?.first,
                          let maskPixelBuffer = result.pixelBuffer else {
                        // If person segmentation fails, try object segmentation
                        let maskedImage = self.fallbackSegmentation(inputImage: inputImage)
                        continuation.resume(returning: maskedImage)
                        return
                    }
                    
                    let maskImage = CIImage(cvPixelBuffer: maskPixelBuffer)
                    
                    // Scale mask to match input image
                    let scaleX = inputImage.extent.width / maskImage.extent.width
                    let scaleY = inputImage.extent.height / maskImage.extent.height
                    let scaledMask = maskImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
                    
                    // Apply mask to create transparent background
                    let maskedImage = inputImage.applyingFilter("CIBlendWithMask", parameters: [
                        kCIInputMaskImageKey: scaledMask,
                        kCIInputBackgroundImageKey: CIImage.empty()
                    ])
                    
                    guard let cgImage = self.context.createCGImage(maskedImage, from: inputImage.extent) else {
                        continuation.resume(throwing: ImageProcessingError.processingFailed)
                        return
                    }
                    
                    let outputImage = UIImage(cgImage: cgImage)
                    continuation.resume(returning: outputImage)
                    
                } catch {
                    let maskedImage = self.fallbackSegmentation(inputImage: inputImage)
                    continuation.resume(returning: maskedImage)
                }
            }
        }
    }
    
    // MARK: - Fallback Segmentation
    private func fallbackSegmentation(inputImage: CIImage) -> UIImage {
        // Use saliency detection as fallback
        let request = VNGenerateAttentionBasedSaliencyImageRequest()
        let handler = VNImageRequestHandler(ciImage: inputImage, options: [:])
        
        do {
            try handler.perform([request])
            
            if let result = request.results?.first,
               let saliencyMap = result.pixelBuffer {
                let maskImage = CIImage(cvPixelBuffer: saliencyMap)
                
                // Scale mask
                let scaleX = inputImage.extent.width / maskImage.extent.width
                let scaleY = inputImage.extent.height / maskImage.extent.height
                let scaledMask = maskImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
                
                // Enhance contrast of mask
                let enhancedMask = scaledMask
                    .applyingFilter("CIColorControls", parameters: [kCIInputContrastKey: 2.0])
                    .applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: 0.5])
                
                let maskedImage = inputImage.applyingFilter("CIBlendWithMask", parameters: [
                    kCIInputMaskImageKey: enhancedMask,
                    kCIInputBackgroundImageKey: CIImage.empty()
                ])
                
                if let cgImage = context.createCGImage(maskedImage, from: inputImage.extent) {
                    return UIImage(cgImage: cgImage)
                }
            }
        } catch {
            print("Fallback segmentation failed: \(error)")
        }
        
        // Return original if all fails
        if let cgImage = context.createCGImage(inputImage, from: inputImage.extent) {
            return UIImage(cgImage: cgImage)
        }
        return UIImage()
    }
    
    // MARK: - Subject Lifting (iOS 17+)
    @available(iOS 17.0, *)
    func liftSubject(from image: UIImage) async throws -> UIImage {
        guard let inputImage = CIImage(image: image) else {
            throw ImageProcessingError.invalidImage
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                guard let self = self else {
                    continuation.resume(throwing: ImageProcessingError.processingFailed)
                    return
                }
                
                let request = VNGenerateForegroundInstanceMaskRequest()
                let handler = VNImageRequestHandler(ciImage: inputImage, options: [:])
                
                do {
                    try handler.perform([request])
                    
                    guard let result = request.results?.first else {
                        continuation.resume(throwing: ImageProcessingError.noSubjectFound)
                        return
                    }
                    
                    let maskPixelBuffer = try result.generateMaskedImage(
                        ofInstances: result.allInstances,
                        from: handler,
                        croppedToInstancesExtent: false
                    )
                    
                    let maskImage = CIImage(cvPixelBuffer: maskPixelBuffer)
                    
                    if let cgImage = self.context.createCGImage(maskImage, from: maskImage.extent) {
                        let outputImage = UIImage(cgImage: cgImage)
                        continuation.resume(returning: outputImage)
                    } else {
                        continuation.resume(throwing: ImageProcessingError.processingFailed)
                    }
                    
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    // MARK: - Color Analysis
    func analyzeDominantColors(from image: UIImage, count: Int = 5) -> [UIColor] {
        guard let cgImage = image.cgImage else { return [] }
        
        let width = 50
        let height = 50
        
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return [] }
        
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        guard let data = context.data else { return [] }
        
        var colorCounts: [String: (color: UIColor, count: Int)] = [:]
        let pointer = data.bindMemory(to: UInt8.self, capacity: width * height * 4)
        
        for y in 0..<height {
            for x in 0..<width {
                let offset = (y * width + x) * 4
                let r = pointer[offset]
                let g = pointer[offset + 1]
                let b = pointer[offset + 2]
                let a = pointer[offset + 3]
                
                // Skip transparent pixels
                guard a > 128 else { continue }
                
                // Quantize colors to reduce variations
                let qr = (r / 32) * 32
                let qg = (g / 32) * 32
                let qb = (b / 32) * 32
                
                let key = "\(qr)-\(qg)-\(qb)"
                let color = UIColor(
                    red: CGFloat(r) / 255.0,
                    green: CGFloat(g) / 255.0,
                    blue: CGFloat(b) / 255.0,
                    alpha: 1.0
                )
                
                if var existing = colorCounts[key] {
                    existing.count += 1
                    colorCounts[key] = existing
                } else {
                    colorCounts[key] = (color, 1)
                }
            }
        }
        
        // Sort by count and return top colors
        return colorCounts.values
            .sorted { $0.count > $1.count }
            .prefix(count)
            .map(\.color)
    }
    
    // MARK: - Map UIColor to ClothingColor
    func mapToClothingColor(_ uiColor: UIColor) -> ClothingColor {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: nil)
        
        // Convert to HSB for easier color matching
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        uiColor.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: nil)
        
        // Very low saturation = grayscale
        if saturation < 0.1 {
            if brightness < 0.2 { return .black }
            if brightness > 0.9 { return .white }
            return .gray
        }
        
        // Very high brightness and low saturation = cream/beige
        if brightness > 0.8 && saturation < 0.3 {
            if red > green && red > blue { return .cream }
            return .beige
        }
        
        // Map by hue
        let hueDegrees = hue * 360
        
        switch hueDegrees {
        case 0..<15, 345..<360:
            return .red
        case 15..<45:
            return saturation > 0.5 ? .orange : .brown
        case 45..<70:
            return .yellow
        case 70..<150:
            return .green
        case 150..<200:
            return .blue
        case 200..<260:
            return brightness < 0.3 ? .navy : .blue
        case 260..<290:
            return .purple
        case 290..<345:
            return .pink
        default:
            return .multicolor
        }
    }
    
    // MARK: - Image Composition
    func createOutfitPreview(items: [UIImage], canvasSize: CGSize = CGSize(width: 400, height: 600)) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(canvasSize, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        // White background
        UIColor.white.setFill()
        UIRectFill(CGRect(origin: .zero, size: canvasSize))
        
        // Layout items vertically
        let itemCount = items.count
        guard itemCount > 0 else {
            return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        }
        
        let spacing: CGFloat = 10
        let availableHeight = canvasSize.height - CGFloat(itemCount + 1) * spacing
        let itemHeight = availableHeight / CGFloat(itemCount)
        
        for (index, item) in items.enumerated() {
            let y = spacing + CGFloat(index) * (itemHeight + spacing)
            
            // Calculate aspect-fit size
            let aspectRatio = item.size.width / item.size.height
            var drawWidth = canvasSize.width - 2 * spacing
            var drawHeight = itemHeight
            
            if aspectRatio > drawWidth / drawHeight {
                drawHeight = drawWidth / aspectRatio
            } else {
                drawWidth = drawHeight * aspectRatio
            }
            
            let x = (canvasSize.width - drawWidth) / 2
            let adjustedY = y + (itemHeight - drawHeight) / 2
            
            let drawRect = CGRect(x: x, y: adjustedY, width: drawWidth, height: drawHeight)
            item.draw(in: drawRect)
        }
        
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }
    
    // MARK: - Mannequin Composition
    func createMannequinPreview(
        top: UIImage?,
        bottom: UIImage?,
        shoes: UIImage?,
        accessories: [UIImage] = [],
        canvasSize: CGSize = CGSize(width: 400, height: 700)
    ) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(canvasSize, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        // Light gradient background
        let gradient = CAGradientLayer()
        gradient.frame = CGRect(origin: .zero, size: canvasSize)
        gradient.colors = [
            UIColor.systemGray6.cgColor,
            UIColor.white.cgColor
        ]
        
        if let context = UIGraphicsGetCurrentContext() {
            gradient.render(in: context)
        }
        
        let padding: CGFloat = 20
        let contentWidth = canvasSize.width - 2 * padding
        
        // Top (40% of height)
        if let topImage = top {
            let topHeight = canvasSize.height * 0.4
            let topRect = calculateFitRect(
                for: topImage.size,
                in: CGRect(x: padding, y: padding, width: contentWidth, height: topHeight)
            )
            topImage.draw(in: topRect)
        }
        
        // Bottom (35% of height)
        if let bottomImage = bottom {
            let bottomY = canvasSize.height * 0.4 + padding
            let bottomHeight = canvasSize.height * 0.35
            let bottomRect = calculateFitRect(
                for: bottomImage.size,
                in: CGRect(x: padding, y: bottomY, width: contentWidth, height: bottomHeight)
            )
            bottomImage.draw(in: bottomRect)
        }
        
        // Shoes (20% of height)
        if let shoesImage = shoes {
            let shoesY = canvasSize.height * 0.78
            let shoesHeight = canvasSize.height * 0.18
            let shoesRect = calculateFitRect(
                for: shoesImage.size,
                in: CGRect(x: padding, y: shoesY, width: contentWidth, height: shoesHeight)
            )
            shoesImage.draw(in: shoesRect)
        }
        
        // Accessories (overlay in corners)
        let accessorySize: CGFloat = 80
        for (index, accessory) in accessories.prefix(4).enumerated() {
            let x: CGFloat
            let y: CGFloat
            
            switch index {
            case 0: // Top-right
                x = canvasSize.width - accessorySize - padding
                y = padding
            case 1: // Top-left
                x = padding
                y = padding
            case 2: // Bottom-right
                x = canvasSize.width - accessorySize - padding
                y = canvasSize.height - accessorySize - padding
            default: // Bottom-left
                x = padding
                y = canvasSize.height - accessorySize - padding
            }
            
            let rect = CGRect(x: x, y: y, width: accessorySize, height: accessorySize)
            accessory.draw(in: rect)
        }
        
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }
    
    private func calculateFitRect(for imageSize: CGSize, in boundingRect: CGRect) -> CGRect {
        let aspectRatio = imageSize.width / imageSize.height
        var width = boundingRect.width
        var height = width / aspectRatio
        
        if height > boundingRect.height {
            height = boundingRect.height
            width = height * aspectRatio
        }
        
        let x = boundingRect.minX + (boundingRect.width - width) / 2
        let y = boundingRect.minY + (boundingRect.height - height) / 2
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

// MARK: - Errors
enum ImageProcessingError: Error, LocalizedError {
    case invalidImage
    case processingFailed
    case noSubjectFound
    
    var errorDescription: String? {
        switch self {
        case .invalidImage: return "Invalid image format"
        case .processingFailed: return "Image processing failed"
        case .noSubjectFound: return "No subject found in image"
        }
    }
}
