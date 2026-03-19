import SwiftUI

// MARK: - Style Boards View
struct StyleBoardsView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @State private var showAddBoard = false
    @State private var boardToDelete: StyleBoard?
    @State private var showDeleteAlert = false

    private var boards: [StyleBoard] { appViewModel.styleBoards(for: projectId) }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            if boards.isEmpty {
                EmptyStateView(
                    icon: "paintpalette",
                    title: "No Style Boards",
                    message: "Create moodboards to define the look and feel of each room.",
                    buttonTitle: "Create Style Board",
                    action: { showAddBoard = true }
                )
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                        ForEach(boards) { board in
                            StyleBoardCard(board: board)
                                .contextMenu {
                                    Button(role: .destructive) {
                                        boardToDelete = board
                                        showDeleteAlert = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    Color.clear.frame(height: 80)
                }
            }
        }
        .navigationTitle("Style Boards")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddBoard = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddBoard) {
            AddStyleBoardView(projectId: projectId)
        }
        .alert("Delete Style Board", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let board = boardToDelete { appViewModel.deleteStyleBoard(board) }
            }
        } message: { Text("Permanently delete this style board?") }
    }
}

// MARK: - Style Board Card
struct StyleBoardCard: View {
    let board: StyleBoard

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Color swatches
            ZStack {
                Rectangle()
                    .fill(board.style.color.opacity(0.15))
                    .frame(height: 100)

                VStack(spacing: 8) {
                    // Style icon
                    Image(systemName: board.style.icon)
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(board.style.color)

                    // Color swatches
                    if !board.colors.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(board.colors.prefix(5), id: \.self) { hexColor in
                                Circle()
                                    .fill(Color(hex: hexColor))
                                    .frame(width: 18, height: 18)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                    .shadow(color: .black.opacity(0.1), radius: 2)
                            }
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(board.name)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.appText)
                    .lineLimit(1)
                Text(board.style.rawValue)
                    .font(.appCaption())
                    .foregroundColor(board.style.color)
                if !board.description.isEmpty {
                    Text(board.description)
                        .font(.system(size: 11, design: .rounded))
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(2)
                }
            }
            .padding(10)
        }
        .background(Color.cardBackground)
        .cornerRadius(14)
        .shadow(color: Color.appText.opacity(0.07), radius: 8, x: 0, y: 2)
        .clipped()
    }
}

// MARK: - Add Style Board
struct AddStyleBoardView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var style: DesignStyle = .modern
    @State private var description = ""
    @State private var notes = ""
    @State private var selectedColors: [String] = []
    @State private var customColorHex = ""
    @State private var showValidationAlert = false

    let presetColors = [
        "E76F51", "8F9779", "E9C46A", "6FA3EF", "2B2D42",
        "FFFFFF", "F0F0F0", "D4A5A5", "A8C5DA", "B8D4B8",
        "FFD700", "FF6B6B", "4ECDC4", "45B7D1", "96CEB4",
        "FFEAA7", "DDA0DD", "98D8C8", "F7DC6F", "82E0AA"
    ]

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Style selector
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(DesignStyle.allCases, id: \.self) { s in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            style = s
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            ZStack {
                                                Circle()
                                                    .fill(style == s ? s.color : s.color.opacity(0.1))
                                                    .frame(width: 46, height: 46)
                                                Image(systemName: s.icon)
                                                    .font(.system(size: 18))
                                                    .foregroundColor(style == s ? .white : s.color)
                                            }
                                            Text(s.rawValue)
                                                .font(.system(size: 10, weight: style == s ? .semibold : .regular, design: .rounded))
                                                .foregroundColor(style == s ? s.color : .appTextSecondary)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 4)
                        }

                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Board Name") {
                                    HSTextField(placeholder: "e.g. Living Room Mood", text: $name)
                                }
                                FormRow("Description") {
                                    HSTextField(placeholder: "Describe the style...", text: $description)
                                }
                                FormRow("Notes") {
                                    HSTextField(placeholder: "Materials, references...", text: $notes)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // Color palette builder
                        HSCard {
                            VStack(alignment: .leading, spacing: 14) {
                                SectionHeader(title: "Color Palette")

                                // Selected colors
                                if !selectedColors.isEmpty {
                                    HStack(spacing: 8) {
                                        ForEach(selectedColors, id: \.self) { hex in
                                            ZStack(alignment: .topTrailing) {
                                                RoundedRectangle(cornerRadius: 8)
                                                    .fill(Color(hex: hex))
                                                    .frame(width: 44, height: 44)
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 8)
                                                            .stroke(Color.white, lineWidth: 2)
                                                    )
                                                    .shadow(color: .black.opacity(0.1), radius: 4)

                                                Button {
                                                    withAnimation {
                                                        selectedColors.removeAll { $0 == hex }
                                                    }
                                                } label: {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .font(.system(size: 14))
                                                        .foregroundColor(.white)
                                                        .background(Circle().fill(Color.black.opacity(0.3)))
                                                }
                                                .offset(x: 4, y: -4)
                                            }
                                        }
                                    }
                                }

                                // Preset colors
                                Text("Choose from presets:")
                                    .font(.appCaption())
                                    .foregroundColor(.appTextSecondary)

                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 10), spacing: 8) {
                                    ForEach(presetColors, id: \.self) { hex in
                                        Button {
                                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                if !selectedColors.contains(hex) && selectedColors.count < 8 {
                                                    selectedColors.append(hex)
                                                }
                                            }
                                        } label: {
                                            Circle()
                                                .fill(Color(hex: hex))
                                                .frame(width: 28, height: 28)
                                                .overlay(
                                                    Circle()
                                                        .stroke(selectedColors.contains(hex) ? Color.appTerracotta : Color.clear, lineWidth: 2.5)
                                                )
                                                .shadow(color: .black.opacity(0.1), radius: 2)
                                        }
                                    }
                                }

                                // Custom hex input
                                HStack(spacing: 10) {
                                    HSTextField(placeholder: "Custom hex (e.g. FF5733)", text: $customColorHex)
                                    Button {
                                        let hex = customColorHex.trimmingCharacters(in: .whitespaces)
                                        if hex.count == 6 && !selectedColors.contains(hex) && selectedColors.count < 8 {
                                            withAnimation {
                                                selectedColors.append(hex)
                                                customColorHex = ""
                                            }
                                        }
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 26))
                                            .foregroundColor(.appTerracotta)
                                    }
                                    .disabled(customColorHex.count != 6)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Create Style Board", icon: "paintpalette.fill") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let board = StyleBoard(
                                projectId: projectId,
                                name: name.trimmingCharacters(in: .whitespaces),
                                style: style,
                                description: description,
                                colors: selectedColors,
                                notes: notes
                            )
                            appViewModel.addStyleBoard(board)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("New Style Board")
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
                Text("Please enter a board name.")
            }
        }
    }
}
