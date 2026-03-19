import SwiftUI

// MARK: - Furniture List
struct FurnitureView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddFurniture = false
    @State private var selectedCategory: FurnitureCategory? = nil
    @State private var itemToDelete: FurnitureItem?
    @State private var showDeleteAlert = false

    private var allFurniture: [FurnitureItem] { appViewModel.furniture(for: projectId) }
    private var filteredFurniture: [FurnitureItem] {
        guard let cat = selectedCategory else { return allFurniture }
        return allFurniture.filter { $0.category == cat }
    }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        CategoryFilterChip(label: "All", icon: "square.grid.2x2",
                                           isSelected: selectedCategory == nil) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedCategory = nil
                            }
                        }
                        ForEach(FurnitureCategory.allCases, id: \.self) { cat in
                            CategoryFilterChip(label: cat.rawValue, icon: cat.icon,
                                               isSelected: selectedCategory == cat) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedCategory = cat
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }

                if filteredFurniture.isEmpty {
                    Spacer()
                    EmptyStateView(
                        icon: "sofa",
                        title: "No Furniture",
                        message: selectedCategory == nil ? "Add furniture items to your project." : "No items in this category.",
                        buttonTitle: selectedCategory == nil ? "Add Furniture" : nil,
                        action: selectedCategory == nil ? { showAddFurniture = true } : nil
                    )
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 12) {
                            ForEach(filteredFurniture) { item in
                                FurnitureItemRow(item: item, currencySymbol: appState.currencySymbol)
                                    .contextMenu {
                                        Button {
                                            appViewModel.toggleFurniturePurchased(item)
                                        } label: {
                                            Label(item.isPurchased ? "Mark Unpurchased" : "Mark Purchased",
                                                  systemImage: item.isPurchased ? "xmark.circle" : "checkmark.circle")
                                        }
                                        Button(role: .destructive) {
                                            itemToDelete = item
                                            showDeleteAlert = true
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                            Color.clear.frame(height: 80)
                        }
                        .padding(.horizontal, 20)
                    }
                }
            }
        }
        .navigationTitle("Furniture")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddFurniture = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddFurniture) {
            AddFurnitureView(projectId: projectId)
        }
        .alert("Delete Item", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let item = itemToDelete {
                    appViewModel.deleteFurniture(item)
                }
            }
        } message: {
            Text("This will permanently delete this furniture item.")
        }
    }
}

// MARK: - Category Filter Chip
struct CategoryFilterChip: View {
    let label: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                Text(label)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular, design: .rounded))
            }
            .foregroundColor(isSelected ? .white : .appText)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.appTerracotta : Color.cardBackground)
            .cornerRadius(20)
            .shadow(color: Color.appText.opacity(0.05), radius: 4, x: 0, y: 1)
        }
    }
}

// MARK: - Furniture Item Row
struct FurnitureItemRow: View {
    let item: FurnitureItem
    let currencySymbol: String
    @EnvironmentObject var appViewModel: AppViewModel

    var body: some View {
        HSCard {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(item.category.color.opacity(0.12))
                        .frame(width: 52, height: 52)
                    Image(systemName: item.category.icon)
                        .font(.system(size: 22, weight: .medium))
                        .foregroundColor(item.category.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(item.name)
                            .font(.appSubheadline())
                            .foregroundColor(.appText)
                        if item.isPurchased {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundColor(.green)
                        }
                    }
                    HStack(spacing: 8) {
                        CategoryBadge(text: item.category.rawValue, color: item.category.color)
                        Text(item.roomName)
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                    if item.width > 0 || item.height > 0 || item.depth > 0 {
                        HStack(spacing: 6) {
                            if item.width > 0 { Text("W:\(Int(item.width))") }
                            if item.height > 0 { Text("H:\(Int(item.height))") }
                            if item.depth > 0 { Text("D:\(Int(item.depth))") }
                        }
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 6) {
                    if item.price > 0 {
                        PriceTag(amount: item.price, symbol: currencySymbol)
                    }
                    if !item.store.isEmpty {
                        Text(item.store)
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            appViewModel.toggleFurniturePurchased(item)
                        }
                    } label: {
                        Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundColor(item.isPurchased ? .green : .appTextSecondary)
                    }
                }
            }
        }
    }
}

// MARK: - Add Furniture
struct AddFurnitureView: View {
    let projectId: UUID
    var preselectedRoom: String = ""
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: FurnitureCategory = .sofa
    @State private var roomName = ""
    @State private var width = 0.0
    @State private var height = 0.0
    @State private var depth = 0.0
    @State private var price = 0.0
    @State private var store = ""
    @State private var notes = ""
    @State private var showValidationAlert = false

    private var rooms: [Room] { appViewModel.rooms(for: projectId) }

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Category selector
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(FurnitureCategory.allCases, id: \.self) { cat in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            category = cat
                                        }
                                    } label: {
                                        VStack(spacing: 6) {
                                            ZStack {
                                                Circle()
                                                    .fill(category == cat ? cat.color : cat.color.opacity(0.1))
                                                    .frame(width: 46, height: 46)
                                                Image(systemName: cat.icon)
                                                    .font(.system(size: 18))
                                                    .foregroundColor(category == cat ? .white : cat.color)
                                            }
                                            Text(cat.rawValue)
                                                .font(.system(size: 10, weight: category == cat ? .semibold : .regular, design: .rounded))
                                                .foregroundColor(category == cat ? cat.color : .appTextSecondary)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 4)
                        }

                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Name") {
                                    HSTextField(placeholder: "e.g. KIVIK Sofa", text: $name)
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
                            }
                        }
                        .padding(.horizontal, 20)

                        HSCard {
                            VStack(spacing: 16) {
                                Text("Dimensions (cm)")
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
                                        HSNumberField(placeholder: "W", value: $width)
                                    }
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Height")
                                            .font(.appCaption())
                                            .foregroundColor(.appTextSecondary)
                                        HSNumberField(placeholder: "H", value: $height)
                                    }
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("Depth")
                                            .font(.appCaption())
                                            .foregroundColor(.appTextSecondary)
                                        HSNumberField(placeholder: "D", value: $depth)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSCard {
                            VStack(spacing: 16) {
                                FormRow("Price (\(appState.currencySymbol))") {
                                    HSNumberField(placeholder: "0.00", value: $price)
                                }
                                FormRow("Store / Brand") {
                                    HSTextField(placeholder: "e.g. IKEA, West Elm", text: $store)
                                }
                                FormRow("Notes") {
                                    HSTextField(placeholder: "Color, material, SKU...", text: $notes)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Add Furniture", icon: "plus.circle.fill") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let item = FurnitureItem(
                                projectId: projectId,
                                roomName: roomName.isEmpty ? "General" : roomName,
                                name: name.trimmingCharacters(in: .whitespaces),
                                category: category,
                                width: width, height: height, depth: depth,
                                price: price, store: store, notes: notes
                            )
                            appViewModel.addFurniture(item)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Add Furniture")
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
                Text("Please enter a furniture name.")
            }
            .onAppear {
                if !preselectedRoom.isEmpty { roomName = preselectedRoom }
            }
        }
    }
}
