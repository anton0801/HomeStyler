import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Skip") {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            hasCompletedOnboarding = true
                        }
                    }
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.appTextSecondary)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }

                // Pages
                TabView(selection: $currentPage) {
                    OnboardingPage1().tag(0)
                    OnboardingPage2().tag(1)
                    OnboardingPage3(onStart: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            hasCompletedOnboarding = true
                        }
                    }).tag(2)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentPage)

                // Bottom controls
                VStack(spacing: 20) {
                    PageIndicator(count: 3, current: currentPage)

                    if currentPage < 2 {
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                currentPage += 1
                            }
                        } label: {
                            HStack {
                                Text("Next")
                                    .font(.appSubheadline())
                                Image(systemName: "arrow.right")
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 16)
                            .background(Color.appTerracotta)
                            .cornerRadius(16)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
    }
}

// MARK: - Onboarding Page 1
struct OnboardingPage1: View {
    @State private var roomsAppeared = false
    @State private var selectedRoom = 0
    let rooms = ["Living Room", "Bedroom", "Kitchen", "Bathroom"]
    let icons = ["sofa", "bed.double", "fork.knife", "shower"]
    let colors: [Color] = [.appTerracotta, .appDustyBlue, .appOlive, .appSand]

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Illustration
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.appTerracotta.opacity(0.08))
                    .frame(width: 280, height: 220)

                VStack(spacing: 12) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(0..<4, id: \.self) { i in
                            RoomCardOnboarding(
                                name: rooms[i],
                                icon: icons[i],
                                color: colors[i],
                                isSelected: selectedRoom == i
                            )
                            .scaleEffect(roomsAppeared ? 1 : 0.5)
                            .opacity(roomsAppeared ? 1 : 0)
                            .animation(
                                .spring(response: 0.5, dampingFraction: 0.65)
                                    .delay(Double(i) * 0.1),
                                value: roomsAppeared
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedRoom = i
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }

            // Text
            VStack(spacing: 12) {
                Text("Design every room")
                    .font(.appLargeTitle())
                    .foregroundColor(.appText)
                    .multilineTextAlignment(.center)

                Text("Create beautiful interiors room by room. Plan, organize, and bring your vision to life.")
                    .font(.appBody())
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                roomsAppeared = true
            }
            // Auto-cycle rooms
            Timer.scheduledTimer(withTimeInterval: 1.2, repeats: true) { _ in
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    selectedRoom = (selectedRoom + 1) % 4
                }
            }
        }
    }
}

struct RoomCardOnboarding: View {
    let name: String
    let icon: String
    let color: Color
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(isSelected ? .white : color)
            Text(name)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(isSelected ? .white : .appText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(isSelected ? color : color.opacity(0.12))
        .cornerRadius(12)
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

// MARK: - Onboarding Page 2
struct OnboardingPage2: View {
    @State private var furnitureItems: [(String, CGSize)] = [
        ("sofa", CGSize(width: 0, height: 0)),
        ("bed.double", CGSize(width: 0, height: 0)),
        ("table.furniture", CGSize(width: 0, height: 0)),
        ("chair", CGSize(width: 0, height: 0))
    ]
    @State private var appeared = false
    @State private var dragItem = 0
    @State private var plannerScale: CGFloat = 0.8

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Planner Illustration
            ZStack {
                // Room outline
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.appOlive, lineWidth: 2.5)
                    .frame(width: 260, height: 200)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.appOlive.opacity(0.05))
                    )

                // Furniture icons on canvas
                Group {
                    FurniturePiece(icon: "sofa", color: .appTerracotta, size: CGSize(width: 70, height: 36))
                        .offset(x: -60, y: 40)
                        .scaleEffect(appeared ? 1 : 0)

                    FurniturePiece(icon: "table.furniture", color: .appSand, size: CGSize(width: 44, height: 44))
                        .offset(x: -60, y: -10)
                        .scaleEffect(appeared ? 1 : 0)

                    FurniturePiece(icon: "bed.double", color: .appDustyBlue, size: CGSize(width: 60, height: 52))
                        .offset(x: 65, y: 20)
                        .scaleEffect(appeared ? 1 : 0)

                    FurniturePiece(icon: "chair", color: .appOlive, size: CGSize(width: 30, height: 30))
                        .offset(x: 30, y: -50)
                        .scaleEffect(appeared ? 1 : 0)
                        .rotationEffect(.degrees(appeared ? 15 : 0))
                }
                .animation(.spring(response: 0.6, dampingFraction: 0.65).delay(0.2), value: appeared)

                // Measurement indicators
                if appeared {
                    HStack(spacing: 4) {
                        Rectangle()
                            .fill(Color.appTerracotta)
                            .frame(width: 60, height: 1.5)
                        Text("5.4m")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.appTerracotta)
                        Rectangle()
                            .fill(Color.appTerracotta)
                            .frame(width: 60, height: 1.5)
                    }
                    .offset(y: 95)
                    .transition(.opacity)
                }
            }
            .scaleEffect(plannerScale)
            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: plannerScale)

            // Text
            VStack(spacing: 12) {
                Text("Plan furniture layout")
                    .font(.appLargeTitle())
                    .foregroundColor(.appText)
                    .multilineTextAlignment(.center)

                Text("Arrange furniture and visualize your space. Move items freely to find the perfect layout.")
                    .font(.appBody())
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                appeared = true
                plannerScale = 1.0
            }
        }
    }
}

struct FurniturePiece: View {
    let icon: String
    let color: Color
    let size: CGSize

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(color.opacity(0.15))
                .frame(width: size.width, height: size.height)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(color, lineWidth: 1.5)
                )
            Image(systemName: icon)
                .font(.system(size: min(size.width, size.height) * 0.4))
                .foregroundColor(color)
        }
    }
}

// MARK: - Onboarding Page 3
struct OnboardingPage3: View {
    let onStart: () -> Void
    @State private var cardOffsets: [CGFloat] = [80, 160, 240]
    @State private var appeared = false
    @State private var buttonScale: CGFloat = 0.9
    @State private var buttonOpacity: Double = 0

    let items = [
        ("sofa", "Corner Sofa", "Living Room", "$1,200", Color.appTerracotta),
        ("lamp.ceiling", "Pendant Light", "Kitchen", "$280", Color.appSand),
        ("square.grid.3x3", "Area Rug", "Bedroom", "$450", Color.appDustyBlue)
    ]

    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Item cards stack
            ZStack {
                ForEach(Array(items.enumerated().reversed()), id: \.offset) { index, item in
                    ShoppingCardPreview(
                        icon: item.0,
                        name: item.1,
                        room: item.2,
                        price: item.3,
                        color: item.4
                    )
                    .offset(y: appeared ? CGFloat(index) * (-12) : cardOffsets[index])
                    .scaleEffect(appeared ? 1.0 - CGFloat(index) * 0.04 : 0.9)
                    .opacity(appeared ? 1.0 - Double(index) * 0.2 : 0)
                    .animation(
                        .spring(response: 0.6, dampingFraction: 0.7).delay(Double(index) * 0.12),
                        value: appeared
                    )
                }
            }
            .frame(height: 140)

            // Text
            VStack(spacing: 12) {
                Text("Track decor & purchases")
                    .font(.appLargeTitle())
                    .foregroundColor(.appText)
                    .multilineTextAlignment(.center)

                Text("Keep track of everything you want to buy. Manage your shopping list and budget in one place.")
                    .font(.appBody())
                    .foregroundColor(.appTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            // Start button
            Button(action: onStart) {
                HStack(spacing: 10) {
                    Image(systemName: "house.fill")
                        .font(.system(size: 18, weight: .semibold))
                    Text("Start Planning")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 50)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(
                        colors: [Color.appTerracotta, Color.appTerracotta.opacity(0.8)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)
                .shadow(color: Color.appTerracotta.opacity(0.35), radius: 12, x: 0, y: 6)
                .scaleEffect(buttonScale)
                .opacity(buttonOpacity)
            }

            Spacer()
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                appeared = true
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.6)) {
                buttonScale = 1.0
                buttonOpacity = 1.0
            }
        }
    }
}

struct ShoppingCardPreview: View {
    let icon: String
    let name: String
    let room: String
    let price: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 46, height: 46)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(name)
                    .font(.appSubheadline())
                    .foregroundColor(.appText)
                Text(room)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }

            Spacer()

            Text(price)
                .font(.appSubheadline())
                .foregroundColor(.appTerracotta)
        }
        .padding(16)
        .frame(width: 300)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.appText.opacity(0.08), radius: 10, x: 0, y: 4)
    }
}

#Preview {
    OnboardingView()
}
