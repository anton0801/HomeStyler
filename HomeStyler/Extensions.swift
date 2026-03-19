import SwiftUI
import UIKit

// MARK: - Color Extensions
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    static let warmBackground = Color(hex: "FFF6ED")
    static let cardBackground = Color(hex: "FFFFFF")
    static let appTerracotta = Color(hex: "E76F51")
    static let appOlive = Color(hex: "8F9779")
    static let appSand = Color(hex: "E9C46A")
    static let appDustyBlue = Color(hex: "6FA3EF")
    static let appText = Color(hex: "2B2D42")
    static let appTextSecondary = Color(hex: "6B7280")
}

// MARK: - Font Extensions
extension Font {
    static func appTitle() -> Font { .system(size: 28, weight: .bold, design: .rounded) }
    static func appHeadline() -> Font { .system(size: 20, weight: .semibold, design: .rounded) }
    static func appSubheadline() -> Font { .system(size: 16, weight: .medium, design: .rounded) }
    static func appBody() -> Font { .system(size: 15, weight: .regular, design: .rounded) }
    static func appCaption() -> Font { .system(size: 12, weight: .regular, design: .rounded) }
    static func appLargeTitle() -> Font { .system(size: 34, weight: .heavy, design: .rounded) }
}

// MARK: - View Extensions
extension View {
    func cardStyle(cornerRadius: CGFloat = 16) -> some View {
        self
            .background(Color.cardBackground)
            .cornerRadius(cornerRadius)
            .shadow(color: Color.appText.opacity(0.07), radius: 8, x: 0, y: 2)
    }

    func springAnimation() -> some View {
        self.animation(.spring(response: 0.4, dampingFraction: 0.7), value: UUID())
    }
}

// MARK: - Number Formatting
extension Double {
    func currencyFormatted(symbol: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: self)) ?? "0"
        return "\(symbol)\(formatted)"
    }

    func dimensionFormatted(unit: String) -> String {
        String(format: "%.2f %@", self, unit)
    }
}

// MARK: - Date Formatting
extension Date {
    func appFormatted() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
}

// MARK: - HSAppButton
struct HSButton: View {
    let title: String
    let icon: String?
    let color: Color
    let action: () -> Void

    init(_ title: String, icon: String? = nil, color: Color = .appTerracotta, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.color = color
        self.action = action
    }

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(title)
                    .font(.appSubheadline())
            }
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(color)
            .cornerRadius(14)
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) { isPressed = true }
                }
                .onEnded { _ in
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) { isPressed = false }
                }
        )
    }
}

// MARK: - HSCard
struct HSCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.appText.opacity(0.06), radius: 10, x: 0, y: 3)
    }
}

// MARK: - SectionHeader
struct SectionHeader: View {
    let title: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack {
            Text(title)
                .font(.appHeadline())
                .foregroundColor(.appText)
            Spacer()
            if let actionTitle = actionTitle, let action = action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.appCaption())
                        .foregroundColor(.appTerracotta)
                }
            }
        }
    }
}

// MARK: - EmptyStateView
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var buttonTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 52))
                .foregroundColor(.appOlive.opacity(0.6))
            Text(title)
                .font(.appHeadline())
                .foregroundColor(.appText)
            Text(message)
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            if let buttonTitle = buttonTitle, let action = action {
                Button(action: action) {
                    Text(buttonTitle)
                        .font(.appSubheadline())
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .padding(.vertical, 40)
    }
}

// MARK: - HSTextField
struct HSTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        TextField(placeholder, text: $text)
            .font(.appBody())
            .keyboardType(keyboardType)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.warmBackground)
            .cornerRadius(12)
            .foregroundColor(.appText)
    }
}

// MARK: - HSNumberField
struct HSNumberField: View {
    let placeholder: String
    @Binding var value: Double

    var text: Binding<String> {
        Binding(
            get: { value == 0 ? "" : String(format: "%g", value) },
            set: { value = Double($0) ?? 0 }
        )
    }

    var body: some View {
        TextField(placeholder, text: text)
            .font(.appBody())
            .keyboardType(.decimalPad)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.warmBackground)
            .cornerRadius(12)
            .foregroundColor(.appText)
    }
}

// MARK: - FormRow
struct FormRow<Content: View>: View {
    let label: String
    let content: Content

    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
                .textCase(.uppercase)
                .tracking(0.5)
            content
        }
    }
}

// MARK: - PageIndicator
struct PageIndicator: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == current ? Color.appTerracotta : Color.appTerracotta.opacity(0.3))
                    .frame(width: i == current ? 24 : 8, height: 8)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: current)
            }
        }
    }
}

// MARK: - PriceTag
struct PriceTag: View {
    let amount: Double
    let symbol: String

    var body: some View {
        Text(amount.currencyFormatted(symbol: symbol))
            .font(.appCaption())
            .foregroundColor(.appTerracotta)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.appTerracotta.opacity(0.12))
            .cornerRadius(8)
    }
}

// MARK: - CategoryBadge
struct CategoryBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.appCaption())
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.12))
            .cornerRadius(8)
    }
}
