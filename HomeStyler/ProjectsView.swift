import SwiftUI

// MARK: - Projects List
struct ProjectsView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddProject = false
    @State private var projectToDelete: Project?
    @State private var showDeleteAlert = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                if appViewModel.projects.isEmpty {
                    EmptyStateView(
                        icon: "folder.badge.plus",
                        title: "No Projects Yet",
                        message: "Create your first interior project to get started.",
                        buttonTitle: "Create Project",
                        action: { showAddProject = true }
                    )
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {
                            ForEach(appViewModel.projects) { project in
                                NavigationLink(destination: ProjectDetailView(project: project)) {
                                    ProjectCard(project: project, currencySymbol: appState.currencySymbol)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .contextMenu {
                                    Button {
                                        appViewModel.setSelectedProject(project)
                                    } label: {
                                        Label("Set as Active", systemImage: "checkmark.circle")
                                    }
                                    Button(role: .destructive) {
                                        projectToDelete = project
                                        showDeleteAlert = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                            Color.clear.frame(height: 100)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    }
                }
            }
            .navigationTitle("Projects")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.appTerracotta)
                    }
                }
            }
            .sheet(isPresented: $showAddProject) {
                AddProjectView()
            }
            .alert("Delete Project", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let project = projectToDelete {
                        appViewModel.deleteProject(project)
                    }
                }
            } message: {
                Text("This will permanently delete the project and all its data.")
            }
        }
    }
}

// MARK: - Project Card
struct ProjectCard: View {
    let project: Project
    let currencySymbol: String
    @EnvironmentObject var appViewModel: AppViewModel

    var isActive: Bool { appViewModel.selectedProjectId == project.id }
    var spent: Double { appViewModel.totalSpent(for: project.id) }

    var body: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 8) {
                            Text(project.name)
                                .font(.appHeadline())
                                .foregroundColor(.appText)
                            if isActive {
                                Text("ACTIVE")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(.appTerracotta)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.appTerracotta.opacity(0.12))
                                    .cornerRadius(6)
                            }
                        }
                        Text(project.apartmentType)
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .fill(Color.appTerracotta.opacity(0.1))
                            .frame(width: 46, height: 46)
                        Image(systemName: "house.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.appTerracotta)
                    }
                }

                // Stats row
                HStack(spacing: 16) {
                    ProjectStat(icon: "square.grid.2x2", value: "\(project.roomCount)", label: "Rooms")
                    ProjectStat(icon: "sofa", value: "\(project.furnitureCount)", label: "Items")
                    ProjectStat(icon: "ruler", value: "\(Int(project.area))m²", label: "Area")
                }

                // Budget progress
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Budget: \(project.budget.currencyFormatted(symbol: currencySymbol))")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        Spacer()
                        Text("Spent: \(spent.currencyFormatted(symbol: currencySymbol))")
                            .font(.appCaption())
                            .foregroundColor(.appTerracotta)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.appTerracotta.opacity(0.12))
                                .frame(height: 6)
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.appTerracotta)
                                .frame(width: geo.size.width * project.progress, height: 6)
                        }
                    }
                    .frame(height: 6)
                }

                // Dates
                HStack {
                    Image(systemName: "calendar")
                        .font(.system(size: 12))
                        .foregroundColor(.appTextSecondary)
                    Text("Started \(project.startDate.appFormatted())")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(.appTextSecondary)
                }
            }
        }
    }
}

struct ProjectStat: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(.appOlive)
            Text(value)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.appText)
            Text(label)
                .font(.system(size: 12, design: .rounded))
                .foregroundColor(.appTextSecondary)
        }
    }
}

// MARK: - Project Detail
struct ProjectDetailView: View {
    let project: Project
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var showRooms = false
    @State private var showFurniture = false
    @State private var showShopping = false
    @State private var showBudget = false
    @State private var showMeasurements = false
    @State private var showNotes = false
    @State private var showIdeas = false
    @State private var showStyleBoards = false
    @State private var showPhotos = false
    @State private var showReports = false
    @State private var showLayout = false

    private var rooms: [Room] { appViewModel.rooms(for: project.id) }
    private var furniture: [FurnitureItem] { appViewModel.furniture(for: project.id) }
    private var spent: Double { appViewModel.totalSpent(for: project.id) }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Project stats
                    projectStatsCard
                        .padding(.horizontal, 20)

                    // Navigation grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ProjectNavCard(icon: "square.grid.2x2", title: "Rooms",
                                       value: "\(rooms.count)", color: .appTerracotta) {
                            showRooms = true
                        }
                        ProjectNavCard(icon: "sofa", title: "Furniture",
                                       value: "\(furniture.count)", color: .appDustyBlue) {
                            showFurniture = true
                        }
                        ProjectNavCard(icon: "cart", title: "Shopping",
                                       value: "\(appViewModel.shopping(for: project.id).count)", color: .appOlive) {
                            showShopping = true
                        }
                        ProjectNavCard(icon: "chart.pie", title: "Budget",
                                       value: spent.currencyFormatted(symbol: appState.currencySymbol),
                                       color: .appSand) {
                            showBudget = true
                        }
                        ProjectNavCard(icon: "ruler", title: "Measurements",
                                       value: "\(appViewModel.measurements(for: project.id).count)", color: .appTerracotta) {
                            showMeasurements = true
                        }
                        ProjectNavCard(icon: "note.text", title: "Notes",
                                       value: "\(appViewModel.notes(for: project.id).count)", color: .appOlive) {
                            showNotes = true
                        }
                        ProjectNavCard(icon: "lightbulb", title: "Ideas",
                                       value: "\(appViewModel.ideas(for: project.id).count)", color: .appDustyBlue) {
                            showIdeas = true
                        }
                        ProjectNavCard(icon: "photo.on.rectangle.angled", title: "Photos",
                                       value: "\(appViewModel.photos(for: project.id).count)", color: .appSand) {
                            showPhotos = true
                        }
                        ProjectNavCard(icon: "paintpalette", title: "Style Boards",
                                       value: "\(appViewModel.styleBoards(for: project.id).count)", color: .appTerracotta) {
                            showStyleBoards = true
                        }
                        ProjectNavCard(icon: "doc.text.below.echelon", title: "Reports",
                                       value: "View", color: .appOlive) {
                            showReports = true
                        }
                    }
                    .padding(.horizontal, 20)

                    Color.clear.frame(height: 80)
                }
                .padding(.top, 8)
            }
        }
        .navigationTitle(project.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    appViewModel.setSelectedProject(project)
                } label: {
                    Text(appViewModel.selectedProjectId == project.id ? "Active" : "Set Active")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        // Navigation destinations
        .background(
            Group {
                NavigationLink(destination: RoomsView(projectId: project.id), isActive: $showRooms) { EmptyView() }
                NavigationLink(destination: FurnitureView(projectId: project.id), isActive: $showFurniture) { EmptyView() }
                NavigationLink(destination: ShoppingProjectView(projectId: project.id), isActive: $showShopping) { EmptyView() }
                NavigationLink(destination: BudgetProjectView(projectId: project.id), isActive: $showBudget) { EmptyView() }
                NavigationLink(destination: MeasurementsView(projectId: project.id), isActive: $showMeasurements) { EmptyView() }
                NavigationLink(destination: NotesView(projectId: project.id), isActive: $showNotes) { EmptyView() }
                NavigationLink(destination: IdeasView(projectId: project.id), isActive: $showIdeas) { EmptyView() }
                NavigationLink(destination: StyleBoardsView(projectId: project.id), isActive: $showStyleBoards) { EmptyView() }
                NavigationLink(destination: PhotosView(projectId: project.id), isActive: $showPhotos) { EmptyView() }
                NavigationLink(destination: ReportsView(projectId: project.id), isActive: $showReports) { EmptyView() }
            }
        )
    }

    var projectStatsCard: some View {
        HSCard {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Budget")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        Text(project.budget.currencyFormatted(symbol: appState.currencySymbol))
                            .font(.appHeadline())
                            .foregroundColor(.appText)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Spent")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        Text(spent.currencyFormatted(symbol: appState.currencySymbol))
                            .font(.appHeadline())
                            .foregroundColor(.appTerracotta)
                    }
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.appTerracotta.opacity(0.12))
                            .frame(height: 10)
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(
                                colors: [Color.appTerracotta, Color.appSand],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: geo.size.width * project.progress, height: 10)
                    }
                }
                .frame(height: 10)

                if !project.notes.isEmpty {
                    Text(project.notes)
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

struct ProjectNavCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    let action: () -> Void
    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    ZStack {
                        Circle()
                            .fill(color.opacity(0.12))
                            .frame(width: 38, height: 38)
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(color)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(.appTextSecondary)
                }
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(.appText)
                Text(title)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.appText.opacity(0.05), radius: 8, x: 0, y: 2)
            .scaleEffect(isPressed ? 0.96 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { isPressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isPressed = false } }
        )
    }
}

// MARK: - Add Project
struct AddProjectView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var apartmentType = "Apartment"
    @State private var area = 0.0
    @State private var startDate = Date()
    @State private var budget = 0.0
    @State private var notes = ""
    @State private var showValidationAlert = false

    let apartmentTypes = ["Studio", "Apartment", "2-Bedroom", "3-Bedroom", "House", "Villa", "Office"]

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Project Name") {
                                    HSTextField(placeholder: "e.g. My Dream Apartment", text: $name)
                                }
                                FormRow("Type") {
                                    Picker("Type", selection: $apartmentType) {
                                        ForEach(apartmentTypes, id: \.self) { type in
                                            Text(type).tag(type)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.warmBackground)
                                    .cornerRadius(12)
                                }
                                FormRow("Total Area (m²)") {
                                    HSNumberField(placeholder: "e.g. 75", value: $area)
                                }
                                FormRow("Start Date") {
                                    DatePicker("Start Date", selection: $startDate, displayedComponents: .date)
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(Color.warmBackground)
                                        .cornerRadius(12)
                                        .labelsHidden()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                FormRow("Total Budget") {
                                    HSNumberField(placeholder: "e.g. 10000", value: $budget)
                                }
                                FormRow("Notes") {
                                    ZStack(alignment: .topLeading) {
                                        if notes.isEmpty {
                                            Text("Any notes about the project...")
                                                .font(.appBody())
                                                .foregroundColor(.appTextSecondary)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 14)
                                        }
                                        TextEditor(text: $notes)
                                            .font(.appBody())
                                            .frame(minHeight: 80)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(Color.warmBackground)
                                            .cornerRadius(12)
                                            .opacity(notes.isEmpty ? 0.3 : 1)
                                    }
                                    .background(Color.warmBackground)
                                    .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Create Project", icon: "plus.circle.fill") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let project = Project(
                                name: name.trimmingCharacters(in: .whitespaces),
                                apartmentType: apartmentType,
                                area: area,
                                startDate: startDate,
                                budget: budget,
                                notes: notes
                            )
                            appViewModel.addProject(project)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appTerracotta)
                }
            }
            .alert("Name Required", isPresented: $showValidationAlert) {
                Button("OK") {}
            } message: {
                Text("Please enter a project name.")
            }
        }
    }
}
