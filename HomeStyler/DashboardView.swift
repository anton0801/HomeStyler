import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState

    @State private var showAddRoom = false
    @State private var showAddFurniture = false
    @State private var showAddIdea = false
    @State private var showAddMeasurement = false
    @State private var showProjectPicker = false
    @State private var headerOpacity: Double = 0
    @State private var cardsAppeared = false

    private var project: Project? { appViewModel.selectedProject }
    private var rooms: [Room] { appViewModel.selectedProjectId.map { appViewModel.rooms(for: $0) } ?? [] }
    private var furniture: [FurnitureItem] { appViewModel.selectedProjectId.map { appViewModel.furniture(for: $0) } ?? [] }
    private var spent: Double { appViewModel.selectedProjectId.map { appViewModel.totalSpent(for: $0) } ?? 0 }

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Header
                        dashboardHeader
                            .opacity(headerOpacity)

                        // Active project card
                        if let project = project {
                            activeProjectCard(project)
                                .padding(.horizontal, 20)
                        } else {
                            noProjectCard
                                .padding(.horizontal, 20)
                        }

                        // Quick Actions
                        quickActionsSection
                            .padding(.horizontal, 20)
                            .opacity(cardsAppeared ? 1 : 0)
                            .offset(y: cardsAppeared ? 0 : 20)

                        // Rooms overview
                        if !rooms.isEmpty {
                            roomsOverviewSection
                                .padding(.horizontal, 20)
                                .opacity(cardsAppeared ? 1 : 0)
                                .offset(y: cardsAppeared ? 0 : 20)
                        }

                        // Furniture list
                        if !furniture.isEmpty {
                            recentFurnitureSection
                                .padding(.horizontal, 20)
                                .opacity(cardsAppeared ? 1 : 0)
                                .offset(y: cardsAppeared ? 0 : 20)
                        }

                        // Budget snapshot
                        if let project = project, project.budget > 0 {
                            budgetSnapshot(project)
                                .padding(.horizontal, 20)
                                .opacity(cardsAppeared ? 1 : 0)
                                .offset(y: cardsAppeared ? 0 : 20)
                        }

                        Color.clear.frame(height: 100)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddRoom) {
                if let pid = appViewModel.selectedProjectId {
                    AddRoomView(projectId: pid)
                }
            }
            .sheet(isPresented: $showAddFurniture) {
                if let pid = appViewModel.selectedProjectId {
                    AddFurnitureView(projectId: pid)
                }
            }
            .sheet(isPresented: $showAddIdea) {
                if let pid = appViewModel.selectedProjectId {
                    AddIdeaView(projectId: pid)
                }
            }
            .sheet(isPresented: $showAddMeasurement) {
                if let pid = appViewModel.selectedProjectId {
                    AddMeasurementView(projectId: pid)
                }
            }
            .sheet(isPresented: $showProjectPicker) {
                ProjectPickerSheet()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { headerOpacity = 1 }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.2)) {
                cardsAppeared = true
            }
        }
    }

    // MARK: - Header
    var dashboardHeader: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Home Styler")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.appTextSecondary)
                    .textCase(.uppercase)
                    .tracking(1)
                Text("Dashboard")
                    .font(.appLargeTitle())
                    .foregroundColor(.appText)
            }
            Spacer()
            Button {
                showProjectPicker = true
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.appTerracotta.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    // MARK: - Active Project Card
    func activeProjectCard(_ project: Project) -> some View {
        HSCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Active Project")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                            .textCase(.uppercase)
                            .tracking(0.5)
                        Text(project.name)
                            .font(.appHeadline())
                            .foregroundColor(.appText)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color.appTerracotta.opacity(0.12))
                            .frame(width: 44, height: 44)
                        Image(systemName: "house.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.appTerracotta)
                    }
                }

                // Progress bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Budget Progress")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Text("\(Int(project.progress * 100))%")
                            .font(.appCaption())
                            .foregroundColor(.appTerracotta)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.appTerracotta.opacity(0.12))
                                .frame(height: 8)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.appTerracotta)
                                .frame(width: geo.size.width * project.progress, height: 8)
                        }
                    }
                    .frame(height: 8)
                }

                HStack(spacing: 20) {
                    StatPill(value: "\(project.roomCount)", label: "Rooms", icon: "square.grid.2x2")
                    StatPill(value: "\(project.furnitureCount)", label: "Items", icon: "sofa")
                    StatPill(value: project.apartmentType, label: "Type", icon: "building.2")
                }
            }
        }
    }

    var noProjectCard: some View {
        HSCard {
            VStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.appTerracotta)
                Text("No project selected")
                    .font(.appSubheadline())
                    .foregroundColor(.appText)
                Text("Create a project to get started")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }

    // MARK: - Quick Actions
    var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Quick Actions")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                QuickActionCard(icon: "plus.square.fill", title: "Add Room", color: .appTerracotta) {
                    if appViewModel.selectedProjectId != nil {
                        showAddRoom = true
                    }
                }
                QuickActionCard(icon: "sofa.fill", title: "Add Furniture", color: .appDustyBlue) {
                    if appViewModel.selectedProjectId != nil {
                        showAddFurniture = true
                    }
                }
                QuickActionCard(icon: "lightbulb.fill", title: "Add Idea", color: .appOlive) {
                    if appViewModel.selectedProjectId != nil {
                        showAddIdea = true
                    }
                }
                QuickActionCard(icon: "ruler.fill", title: "Add Measurement", color: .appSand) {
                    if appViewModel.selectedProjectId != nil {
                        showAddMeasurement = true
                    }
                }
            }
        }
    }

    // MARK: - Rooms Overview
    var roomsOverviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Rooms")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(rooms.prefix(5)) { room in
                        NavigationLink(destination: RoomDetailView(room: room)) {
                            RoomOverviewCard(room: room)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
    }

    // MARK: - Recent Furniture
    var recentFurnitureSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Recent Furniture", actionTitle: "See All") {
                // navigation handled by tab
            }

            VStack(spacing: 8) {
                ForEach(furniture.prefix(3)) { item in
                    FurnitureRowMini(item: item, currencySymbol: appState.currencySymbol)
                }
            }
        }
    }

    // MARK: - Budget Snapshot
    func budgetSnapshot(_ project: Project) -> some View {
        HSCard {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Budget Snapshot")

                HStack(spacing: 0) {
                    BudgetStatView(
                        label: "Total",
                        value: project.budget.currencyFormatted(symbol: appState.currencySymbol),
                        color: .appText
                    )
                    Divider().frame(height: 40)
                    BudgetStatView(
                        label: "Spent",
                        value: spent.currencyFormatted(symbol: appState.currencySymbol),
                        color: .appTerracotta
                    )
                    Divider().frame(height: 40)
                    BudgetStatView(
                        label: "Left",
                        value: max(0, project.budget - spent).currencyFormatted(symbol: appState.currencySymbol),
                        color: .appOlive
                    )
                }
            }
        }
    }
}

// MARK: - Supporting Views
struct StatPill: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundColor(.appTextSecondary)
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.appText)
                Text(label)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 50, height: 50)
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(color)
                }
                Text(title)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(.appText)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.appText.opacity(0.05), radius: 8, x: 0, y: 2)
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { isPressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isPressed = false } }
        )
    }
}

struct RoomOverviewCard: View {
    let room: Room

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Circle()
                    .fill(Color.appTerracotta.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: room.roomType.icon)
                    .font(.system(size: 20))
                    .foregroundColor(.appTerracotta)
            }
            Text(room.name)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.appText)
            Text("\(String(format: "%.0f", room.area)) m²")
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
            Text(room.style)
                .font(.appCaption())
                .foregroundColor(.appOlive)
        }
        .padding(14)
        .frame(width: 110)
        .background(Color.cardBackground)
        .cornerRadius(16)
        .shadow(color: Color.appText.opacity(0.06), radius: 8, x: 0, y: 2)
    }
}

struct FurnitureRowMini: View {
    let item: FurnitureItem
    let currencySymbol: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(item.category.color.opacity(0.12))
                    .frame(width: 38, height: 38)
                Image(systemName: item.category.icon)
                    .font(.system(size: 16))
                    .foregroundColor(item.category.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundColor(.appText)
                Text(item.roomName)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }
            Spacer()
            Text(item.price.currencyFormatted(symbol: currencySymbol))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.appTerracotta)
        }
        .padding(12)
        .background(Color.cardBackground)
        .cornerRadius(12)
        .shadow(color: Color.appText.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}

struct BudgetStatView: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Project Picker Sheet
struct ProjectPickerSheet: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                ForEach(appViewModel.projects) { project in
                    Button {
                        appViewModel.setSelectedProject(project)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(project.name)
                                    .font(.appSubheadline())
                                    .foregroundColor(.appText)
                                Text("\(project.roomCount) rooms · \(project.apartmentType)")
                                    .font(.appCaption())
                                    .foregroundColor(.appTextSecondary)
                            }
                            Spacer()
                            if appViewModel.selectedProjectId == project.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.appTerracotta)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.appTerracotta)
                }
            }
        }
    }
}
