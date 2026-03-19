import SwiftUI

// MARK: - Measurements View
struct MeasurementsView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddMeasurement = false
    @State private var measurementToDelete: MeasurementEntry?
    @State private var showDeleteAlert = false
    @State private var selectedRoom: String = "All"

    private var measurements: [MeasurementEntry] { appViewModel.measurements(for: projectId) }
    private var rooms: [String] {
        var roomSet = Set(measurements.map { $0.roomName })
        return ["All"] + Array(roomSet).sorted()
    }
    private var filteredMeasurements: [MeasurementEntry] {
        selectedRoom == "All" ? measurements : measurements.filter { $0.roomName == selectedRoom }
    }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Room filter
                if rooms.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(rooms, id: \.self) { room in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedRoom = room
                                    }
                                } label: {
                                    Text(room)
                                        .font(.system(size: 13, weight: selectedRoom == room ? .semibold : .regular, design: .rounded))
                                        .foregroundColor(selectedRoom == room ? .white : .appText)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(selectedRoom == room ? Color.appOlive : Color.cardBackground)
                                        .cornerRadius(20)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                    }
                }

                if filteredMeasurements.isEmpty {
                    Spacer()
                    EmptyStateView(icon: "ruler",
                                  title: "No Measurements",
                                  message: "Add room dimensions to plan your space precisely.",
                                  buttonTitle: "Add Measurement",
                                  action: { showAddMeasurement = true })
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(filteredMeasurements) { measurement in
                                MeasurementDetailRow(measurement: measurement, unitSymbol: appState.unitLabel)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            measurementToDelete = measurement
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
        }
        .navigationTitle("Measurements")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddMeasurement = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddMeasurement) {
            AddMeasurementView(projectId: projectId, preselectedRoom: selectedRoom == "All" ? "" : selectedRoom)
        }
        .alert("Delete Measurement", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let m = measurementToDelete { appViewModel.deleteMeasurement(m) }
            }
        } message: { Text("Remove this measurement?") }
    }
}

// MARK: - Measurement Detail Row
struct MeasurementDetailRow: View {
    let measurement: MeasurementEntry
    let unitSymbol: String

    var body: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color.appOlive.opacity(0.12))
                                .frame(width: 40, height: 40)
                            Image(systemName: "ruler")
                                .font(.system(size: 18))
                                .foregroundColor(.appOlive)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(measurement.name)
                                .font(.appSubheadline())
                                .foregroundColor(.appText)
                            if !measurement.roomName.isEmpty {
                                Text(measurement.roomName)
                                    .font(.appCaption())
                                    .foregroundColor(.appOlive)
                            }
                        }
                    }
                    Spacer()
                    Text(measurement.unit)
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.warmBackground)
                        .cornerRadius(8)
                }

                HStack(spacing: 0) {
                    if measurement.width > 0 {
                        DimensionPill(label: "Width", value: measurement.width, unit: measurement.unit)
                    }
                    if measurement.height > 0 {
                        if measurement.width > 0 { Divider().frame(height: 40) }
                        DimensionPill(label: "Height", value: measurement.height, unit: measurement.unit)
                    }
                    if measurement.depth > 0 {
                        if measurement.width > 0 || measurement.height > 0 { Divider().frame(height: 40) }
                        DimensionPill(label: "Depth", value: measurement.depth, unit: measurement.unit)
                    }
                }

                if !measurement.notes.isEmpty {
                    Text(measurement.notes)
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
            }
        }
    }
}

struct DimensionPill: View {
    let label: String
    let value: Double
    let unit: String

    var body: some View {
        VStack(spacing: 2) {
            Text(String(format: "%.2f", value))
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.appText)
            Text(label)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Add Measurement
struct AddMeasurementView: View {
    let projectId: UUID
    var preselectedRoom: String = ""
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var roomName = ""
    @State private var width = 0.0
    @State private var height = 0.0
    @State private var depth = 0.0
    @State private var unit = "m"
    @State private var notes = ""
    @State private var showValidationAlert = false

    private var rooms: [Room] { appViewModel.rooms(for: projectId) }

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("What are you measuring?") {
                                    HSTextField(placeholder: "e.g. Main wall, Window, Door", text: $name)
                                }
                                FormRow("Room") {
                                    if rooms.isEmpty {
                                        HSTextField(placeholder: "Room name", text: $roomName)
                                    } else {
                                        Picker("Room", selection: $roomName) {
                                            Text("Select Room").tag("")
                                            ForEach(rooms, id: \.name) { room in
                                                Text(room.name).tag(room.name)
                                            }
                                        }
                                        .pickerStyle(MenuPickerStyle())
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                        .background(Color.warmBackground)
                                        .cornerRadius(12)
                                    }
                                }
                                FormRow("Unit") {
                                    Picker("Unit", selection: $unit) {
                                        Text("Meters (m)").tag("m")
                                        Text("Centimeters (cm)").tag("cm")
                                        Text("Feet (ft)").tag("ft")
                                        Text("Inches (in)").tag("in")
                                    }
                                    .pickerStyle(SegmentedPickerStyle())
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSCard {
                            VStack(spacing: 16) {
                                Text("Dimensions (\(unit))")
                                    .font(.appCaption())
                                    .foregroundColor(.appTextSecondary)
                                    .textCase(.uppercase)
                                    .tracking(0.5)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Width")
                                            .font(.appCaption())
                                            .foregroundColor(.appTextSecondary)
                                        HSNumberField(placeholder: "0.00", value: $width)
                                    }
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Height")
                                            .font(.appCaption())
                                            .foregroundColor(.appTextSecondary)
                                        HSNumberField(placeholder: "0.00", value: $height)
                                    }
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Depth")
                                            .font(.appCaption())
                                            .foregroundColor(.appTextSecondary)
                                        HSNumberField(placeholder: "0.00", value: $depth)
                                    }
                                }

                                FormRow("Notes") {
                                    HSTextField(placeholder: "Any additional info...", text: $notes)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Save Measurement", icon: "ruler.fill") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
                                  width > 0 || height > 0 || depth > 0 else {
                                showValidationAlert = true
                                return
                            }
                            let m = MeasurementEntry(
                                projectId: projectId,
                                roomName: roomName.isEmpty ? "General" : roomName,
                                name: name.trimmingCharacters(in: .whitespaces),
                                width: width, height: height, depth: depth,
                                unit: unit, notes: notes
                            )
                            appViewModel.addMeasurement(m)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Add Measurement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.appTerracotta)
                }
            }
            .alert("Fill Required Fields", isPresented: $showValidationAlert) {
                Button("OK") {}
            } message: {
                Text("Please enter a name and at least one dimension.")
            }
            .onAppear {
                if !preselectedRoom.isEmpty { roomName = preselectedRoom }
            }
        }
    }
}
