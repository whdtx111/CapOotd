import SwiftUI

// MARK: - Animated Button
struct AnimatedButton<Label: View>: View {
    let action: () -> Void
    @ViewBuilder let label: () -> Label
    
    var style: ButtonAnimationStyle = .bounce
    
    enum ButtonAnimationStyle {
        case bounce
        case scale
        case pulse
        case shake
    }
    
    @State private var isPressed = false
    @State private var isPulsing = false
    
    var body: some View {
        Button(action: {
            triggerHaptic()
            action()
        }) {
            label()
                .modifier(animationModifier)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
        .onAppear {
            if style == .pulse {
                withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
        }
    }
    
    @ViewBuilder
    private var animationModifier: some View {
        switch style {
        case .bounce:
            BounceModifier(isPressed: isPressed)
        case .scale:
            ScaleModifier(isPressed: isPressed)
        case .pulse:
            PulseModifier(isPulsing: isPulsing)
        case .shake:
            ShakeModifier(isPressed: isPressed)
        }
    }
    
    private func triggerHaptic() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}

// MARK: - Animation Modifiers
struct BounceModifier: ViewModifier {
    let isPressed: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.92 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
    }
}

struct ScaleModifier: ViewModifier {
    let isPressed: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.95 : 1)
            .opacity(isPressed ? 0.8 : 1)
            .animation(.easeInOut(duration: 0.15), value: isPressed)
    }
}

struct PulseModifier: ViewModifier {
    let isPulsing: Bool
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.05 : 1)
            .opacity(isPulsing ? 0.9 : 1)
    }
}

struct ShakeModifier: ViewModifier {
    let isPressed: Bool
    @State private var shakeOffset: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .offset(x: shakeOffset)
            .onChange(of: isPressed) { _, newValue in
                if newValue {
                    withAnimation(.easeInOut(duration: 0.05).repeatCount(5)) {
                        shakeOffset = 3
                    }
                } else {
                    shakeOffset = 0
                }
            }
    }
}

// MARK: - Primary Button Style
struct PrimaryButtonStyle: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    var isLoading: Bool = false
    var isDisabled: Bool = false
    var color: Color = .accentColor
    
    var body: some View {
        AnimatedButton(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else if let icon = icon {
                    Image(systemName: icon)
                }
                
                Text(title)
            }
            .font(DesignSystem.Typography.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(isDisabled ? Color.gray : color)
            .cornerRadius(16)
        }
        .disabled(isDisabled || isLoading)
    }
}

// MARK: - Secondary Button Style
struct SecondaryButtonStyle: View {
    let title: String
    let icon: String?
    let action: () -> Void
    
    var color: Color = .accentColor
    
    var body: some View {
        AnimatedButton(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                
                Text(title)
            }
            .font(DesignSystem.Typography.callout)
            .foregroundColor(color)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(color.opacity(0.1))
            .cornerRadius(12)
        }
    }
}

// MARK: - Icon Button
struct IconButton: View {
    let icon: String
    let action: () -> Void
    
    var size: CGFloat = 44
    var color: Color = .accentColor
    var backgroundColor: Color = .clear
    
    var body: some View {
        AnimatedButton(action: action) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .medium))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(backgroundColor)
                .clipShape(Circle())
        }
    }
}

// MARK: - Floating Action Button
struct FloatingActionButton: View {
    let icon: String
    let action: () -> Void
    
    var size: CGFloat = 56
    var color: Color = .accentColor
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            HapticFeedback.medium.trigger()
            action()
        }) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size, height: size)
                    .shadow(color: color.opacity(0.4), radius: 10, y: 5)
                
                Image(systemName: icon)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(BounceButtonStyle())
    }
}

// MARK: - Toggle Button
struct ToggleButton: View {
    @Binding var isOn: Bool
    let onIcon: String
    let offIcon: String
    let onColor: Color
    let offColor: Color
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isOn.toggle()
            }
            HapticFeedback.selection.trigger()
        } label: {
            Image(systemName: isOn ? onIcon : offIcon)
                .font(.title2)
                .foregroundColor(isOn ? onColor : offColor)
                .frame(width: 44, height: 44)
                .background(isOn ? onColor.opacity(0.15) : Color(.tertiarySystemFill))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Preview
#Preview {
    ScrollView {
        VStack(spacing: 24) {
            // Primary Buttons
            VStack(spacing: 12) {
                Text("Primary Buttons")
                    .font(.headline)
                
                PrimaryButtonStyle(title: "Get Started", icon: "arrow.right") {}
                
                PrimaryButtonStyle(title: "Loading...", icon: nil, action: {}, isLoading: true)
                
                PrimaryButtonStyle(title: "Disabled", icon: nil, action: {}, isDisabled: true)
            }
            
            // Secondary Buttons
            VStack(spacing: 12) {
                Text("Secondary Buttons")
                    .font(.headline)
                
                HStack {
                    SecondaryButtonStyle(title: "Cancel", icon: nil) {}
                    SecondaryButtonStyle(title: "Share", icon: "square.and.arrow.up") {}
                }
            }
            
            // Icon Buttons
            VStack(spacing: 12) {
                Text("Icon Buttons")
                    .font(.headline)
                
                HStack(spacing: 16) {
                    IconButton(icon: "heart.fill", action: {}, color: .pink)
                    IconButton(icon: "bookmark.fill", action: {}, color: .orange)
                    IconButton(icon: "square.and.arrow.up", action: {}, color: .blue)
                    IconButton(icon: "ellipsis", action: {}, backgroundColor: Color(.tertiarySystemFill))
                }
            }
            
            // FAB
            VStack(spacing: 12) {
                Text("Floating Action Button")
                    .font(.headline)
                
                HStack(spacing: 20) {
                    FloatingActionButton(icon: "plus") {}
                    FloatingActionButton(icon: "camera.fill", color: .purple) {}
                    FloatingActionButton(icon: "sparkles", color: .orange) {}
                }
            }
            
            // Toggle Buttons
            VStack(spacing: 12) {
                Text("Toggle Buttons")
                    .font(.headline)
                
                HStack(spacing: 16) {
                    ToggleButton(
                        isOn: .constant(true),
                        onIcon: "heart.fill",
                        offIcon: "heart",
                        onColor: .pink,
                        offColor: .gray
                    )
                    
                    ToggleButton(
                        isOn: .constant(false),
                        onIcon: "bookmark.fill",
                        offIcon: "bookmark",
                        onColor: .orange,
                        offColor: .gray
                    )
                }
            }
        }
        .padding()
    }
    .background(Color(.systemGroupedBackground))
}
