import SwiftUI

// MARK: - Rooms List
struct RoomsView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddRoom = false
    @State private var roomToDelete: Room?
    @State private var showDeleteAlert = false

    private var rooms: [Room] { appViewModel.rooms(for: projectId) }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            if rooms.isEmpty {
                EmptyStateView(
                    icon: "square.split.2x1",
                    title: "No Rooms",
                    message: "Add your first room to start planning your interior.",
                    buttonTitle: "Add Room",
                    action: { showAddRoom = true }
                )
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        ForEach(rooms) { room in
                            NavigationLink(destination: RoomDetailView(room: room)) {
                                RoomCard(room: room)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .contextMenu {
                                Button(role: .destructive) {
                                    roomToDelete = room
                                    showDeleteAlert = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                        Color.clear.frame(height: 80)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
        }
        .navigationTitle("Rooms")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddRoom = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddRoom) {
            AddRoomView(projectId: projectId)
        }
        .alert("Delete Room", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let room = roomToDelete {
                    appViewModel.deleteRoom(room)
                }
            }
        } message: {
            Text("This will delete the room and its layout data.")
        }
    }
}

// MARK: - Room Card
struct RoomCard: View {
    let room: Room

    var body: some View {
        HSCard {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.appTerracotta.opacity(0.12))
                        .frame(width: 56, height: 56)
                    Image(systemName: room.roomType.icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.appTerracotta)
                }

                VStack(alignment: .leading, spacing: 5) {
                    Text(room.name)
                        .font(.appSubheadline())
                        .foregroundColor(.appText)
                    HStack(spacing: 10) {
                        Label("\(String(format: "%.0f", room.area)) m²", systemImage: "ruler")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        if !room.style.isEmpty {
                            Text("·")
                                .foregroundColor(.appTextSecondary)
                            Text(room.style)
                                .font(.appCaption())
                                .foregroundColor(.appOlive)
                        }
                    }
                    if !room.notes.isEmpty {
                        Text(room.notes)
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                            .lineLimit(1)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}

// MARK: - Room Detail
struct RoomDetailView: View {
    let room: Room
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showLayoutPlanner = false
    @State private var showAddFurniture = false
    @State private var showAddMeasurement = false
    @State private var showAddNote = false
    @State private var showPhotos = false
    @State private var selectedTab = 0

    private var furniture: [FurnitureItem] {
        appViewModel.furnitureItems.filter {
            $0.projectId == room.projectId && $0.roomName == room.name
        }
    }
    private var measurements: [MeasurementEntry] {
        appViewModel.measurements(for: room.projectId).filter { $0.roomName == room.name }
    }
    private var notes: [NoteEntry] {
        appViewModel.notes(for: room.projectId)
    }

    let tabs = ["Furniture", "Layout", "Measurements", "Notes"]

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Room info card
                roomInfoCard
                    .padding(.horizontal, 20)
                    .padding(.top, 12)

                // Tab selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(0..<tabs.count, id: \.self) { i in
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    selectedTab = i
                                }
                            } label: {
                                Text(tabs[i])
                                    .font(.system(size: 14, weight: selectedTab == i ? .semibold : .regular, design: .rounded))
                                    .foregroundColor(selectedTab == i ? .white : .appText)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedTab == i ? Color.appTerracotta : Color.cardBackground)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                // Tab content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        switch selectedTab {
                        case 0: furnitureTab
                        case 1: layoutTab
                        case 2: measurementsTab
                        case 3: notesTab
                        default: EmptyView()
                        }
                        Color.clear.frame(height: 80)
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showAddFurniture = true
                    } label: {
                        Label("Add Furniture", systemImage: "sofa")
                    }
                    Button {
                        showAddMeasurement = true
                    } label: {
                        Label("Add Measurement", systemImage: "ruler")
                    }
                    Button {
                        showAddNote = true
                    } label: {
                        Label("Add Note", systemImage: "note.text.badge.plus")
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddFurniture) {
            AddFurnitureView(projectId: room.projectId, preselectedRoom: room.name)
        }
        .sheet(isPresented: $showAddMeasurement) {
            AddMeasurementView(projectId: room.projectId, preselectedRoom: room.name)
        }
        .sheet(isPresented: $showAddNote) {
            AddNoteView(projectId: room.projectId)
        }
        .sheet(isPresented: $showLayoutPlanner) {
            LayoutPlannerView(room: room)
        }
    }

    var roomInfoCard: some View {
        HSCard {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.appTerracotta.opacity(0.12))
                        .frame(width: 58, height: 58)
                    Image(systemName: room.roomType.icon)
                        .font(.system(size: 26))
                        .foregroundColor(.appTerracotta)
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text(room.name)
                        .font(.appHeadline())
                        .foregroundColor(.appText)
                    HStack(spacing: 10) {
                        Text("\(String(format: "%.1f", room.area)) m²")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        if !room.style.isEmpty {
                            CategoryBadge(text: room.style, color: .appOlive)
                        }
                    }
                }
                Spacer()
            }
        }
    }

    var furnitureTab: some View {
        VStack(spacing: 10) {
            if furniture.isEmpty {
                EmptyStateView(icon: "sofa", title: "No Furniture",
                               message: "Add furniture items to this room.",
                               buttonTitle: "Add Furniture",
                               action: { showAddFurniture = true })
            } else {
                ForEach(furniture) { item in
                    FurnitureItemRow(item: item, currencySymbol: appState.currencySymbol)
                }
            }
        }
    }

    var layoutTab: some View {
        VStack(spacing: 16) {
            // Preview of layout
            LayoutPreviewMini(roomId: room.id)
                .frame(height: 200)
                .background(Color.cardBackground)
                .cornerRadius(16)
                .shadow(color: Color.appText.opacity(0.06), radius: 8, x: 0, y: 2)

            HSButton("Open Layout Planner", icon: "rectangle.3.group") {
                showLayoutPlanner = true
            }
        }
    }

    var measurementsTab: some View {
        VStack(spacing: 10) {
            if measurements.isEmpty {
                EmptyStateView(icon: "ruler", title: "No Measurements",
                               message: "Add room measurements.",
                               buttonTitle: "Add Measurement",
                               action: { showAddMeasurement = true })
            } else {
                ForEach(measurements) { m in
                    MeasurementRow(measurement: m, unitSymbol: appState.unitLabel)
                }
            }
        }
    }

    var notesTab: some View {
        VStack(spacing: 10) {
            if notes.isEmpty {
                EmptyStateView(icon: "note.text", title: "No Notes",
                               message: "Add notes about this room.",
                               buttonTitle: "Add Note",
                               action: { showAddNote = true })
            } else {
                ForEach(notes) { note in
                    NoteRowMini(note: note)
                }
            }
        }
    }
}

// MARK: - Layout Preview Mini
struct LayoutPreviewMini: View {
    let roomId: UUID
    @EnvironmentObject var appViewModel: AppViewModel

    private var items: [LayoutItem] { appViewModel.layoutItems(for: roomId) }

    var body: some View {
        ZStack {
            Color.appOlive.opacity(0.05)
            if items.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "rectangle.3.group")
                        .font(.system(size: 30))
                        .foregroundColor(.appOlive.opacity(0.4))
                    Text("No layout items")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
            } else {
                ForEach(items) { item in
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.appTerracotta.opacity(0.15))
                            .frame(width: item.itemWidth * 0.5, height: item.itemHeight * 0.5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.appTerracotta, lineWidth: 1)
                            )
                        Image(systemName: item.type.icon)
                            .font(.system(size: 12))
                            .foregroundColor(.appTerracotta)
                    }
                    .rotationEffect(.degrees(item.rotation))
                    .offset(x: CGFloat(item.x - 150) * 0.5, y: CGFloat(item.y - 100) * 0.5)
                }
            }
        }
    }
}

// MARK: - Measurement Row
struct MeasurementRow: View {
    let measurement: MeasurementEntry
    let unitSymbol: String

    var body: some View {
        HSCard {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.appOlive.opacity(0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: "ruler")
                        .font(.system(size: 16))
                        .foregroundColor(.appOlive)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(measurement.name)
                        .font(.appSubheadline())
                        .foregroundColor(.appText)
                    HStack(spacing: 8) {
                        if measurement.width > 0 {
                            Text("W: \(measurement.width, specifier: "%.2f") \(measurement.unit)")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        if measurement.height > 0 {
                            Text("H: \(measurement.height, specifier: "%.2f") \(measurement.unit)")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        if measurement.depth > 0 {
                            Text("D: \(measurement.depth, specifier: "%.2f") \(measurement.unit)")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                }
                Spacer()
            }
        }
    }
}

// MARK: - Note Row Mini
struct NoteRowMini: View {
    let note: NoteEntry

    var body: some View {
        HSCard {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(note.category.color.opacity(0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: note.category.icon)
                        .font(.system(size: 16))
                        .foregroundColor(note.category.color)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(note.title)
                        .font(.appSubheadline())
                        .foregroundColor(.appText)
                    Text(note.content)
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(2)
                }
                Spacer()
                if note.isPinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
    }
}

// MARK: - Add Room
struct AddRoomView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var roomType: RoomType = .livingRoom
    @State private var area = 0.0
    @State private var style = ""
    @State private var notes = ""
    @State private var showValidationAlert = false

    let styles = ["Modern", "Scandinavian", "Minimal", "Classic", "Loft", "Boho", "Industrial", "Traditional"]

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Room Name") {
                                    HSTextField(placeholder: "e.g. Master Bedroom", text: $name)
                                }
                                FormRow("Room Type") {
                                    Picker("Room Type", selection: $roomType) {
                                        ForEach(RoomType.allCases, id: \.self) { type in
                                            Label(type.rawValue, systemImage: type.icon).tag(type)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.warmBackground)
                                    .cornerRadius(12)
                                }
                                FormRow("Area (m²)") {
                                    HSNumberField(placeholder: "e.g. 20", value: $area)
                                }
                                FormRow("Style") {
                                    Picker("Style", selection: $style) {
                                        Text("None").tag("")
                                        ForEach(styles, id: \.self) { s in Text(s).tag(s) }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 14)
                                    .background(Color.warmBackground)
                                    .cornerRadius(12)
                                }
                                FormRow("Notes") {
                                    HSTextField(placeholder: "Any notes about this room...", text: $notes)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Add Room", icon: "plus.circle.fill") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let room = Room(
                                projectId: projectId,
                                name: name.trimmingCharacters(in: .whitespaces),
                                roomType: roomType,
                                area: area,
                                style: style,
                                notes: notes
                            )
                            appViewModel.addRoom(room)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Add Room")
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
                Text("Please enter a room name.")
            }
        }
    }
}
