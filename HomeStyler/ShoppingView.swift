import SwiftUI

// MARK: - Shopping View (Tab)
struct ShoppingView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddItem = false
    @State private var showPurchasedOnly = false
    @State private var itemToDelete: ShoppingItem?
    @State private var showDeleteAlert = false

    private var projectId: UUID? { appViewModel.selectedProjectId }
    private var allItems: [ShoppingItem] {
        guard let pid = projectId else { return [] }
        let items = appViewModel.shopping(for: pid)
        return showPurchasedOnly ? items.filter { $0.isPurchased } : items
    }
    private var totalUnpurchased: Double {
        guard let pid = projectId else { return 0 }
        return appViewModel.shopping(for: pid)
            .filter { !$0.isPurchased }
            .reduce(0) { $0 + $1.price }
    }
    private var purchasedCount: Int {
        guard let pid = projectId else { return 0 }
        return appViewModel.shopping(for: pid).filter { $0.isPurchased }.count
    }
    private var totalCount: Int {
        guard let pid = projectId else { return 0 }
        return appViewModel.shopping(for: pid).count
    }

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Summary card
                    if totalCount > 0 {
                        summaryCard
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                            .padding(.bottom, 4)
                    }

                    // Filter toggle
                    HStack {
                        Toggle(isOn: $showPurchasedOnly) {
                            Text("Show purchased only")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .appTerracotta))
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)

                    if allItems.isEmpty {
                        Spacer()
                        EmptyStateView(
                            icon: "cart",
                            title: "Shopping List Empty",
                            message: showPurchasedOnly ? "No purchased items yet." : "Add items you want to buy for your interior.",
                            buttonTitle: showPurchasedOnly ? nil : "Add Item",
                            action: showPurchasedOnly ? nil : { showAddItem = true }
                        )
                        Spacer()
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 10) {
                                // High priority
                                prioritySection(.high)
                                // Medium priority
                                prioritySection(.medium)
                                // Low priority
                                prioritySection(.low)

                                Color.clear.frame(height: 80)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 8)
                        }
                    }
                }
            }
            .navigationTitle("Shopping")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddItem = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.appTerracotta)
                    }
                }
            }
            .sheet(isPresented: $showAddItem) {
                if let pid = projectId {
                    AddShoppingItemView(projectId: pid)
                }
            }
            .alert("Delete Item", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let item = itemToDelete {
                        appViewModel.deleteShoppingItem(item)
                    }
                }
            } message: {
                Text("Remove this item from your shopping list?")
            }
        }
    }

    var summaryCard: some View {
        HSCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("To Buy")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    Text(totalUnpurchased.currencyFormatted(symbol: appState.currencySymbol))
                        .font(.appHeadline())
                        .foregroundColor(.appTerracotta)
                }
                Spacer()
                VStack(alignment: .center, spacing: 4) {
                    Text("\(purchasedCount)/\(totalCount)")
                        .font(.appHeadline())
                        .foregroundColor(.appText)
                    Text("Purchased")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
                Spacer()
                // Progress circle
                ZStack {
                    Circle()
                        .stroke(Color.appTerracotta.opacity(0.15), lineWidth: 6)
                        .frame(width: 50, height: 50)
                    Circle()
                        .trim(from: 0, to: totalCount > 0 ? CGFloat(purchasedCount) / CGFloat(totalCount) : 0)
                        .stroke(Color.appTerracotta, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 50, height: 50)
                        .rotationEffect(.degrees(-90))
                    Text("\(totalCount > 0 ? Int(Double(purchasedCount) / Double(totalCount) * 100) : 0)%")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
    }

    @ViewBuilder
    func prioritySection(_ priority: ShoppingPriority) -> some View {
        let items = allItems.filter { $0.priority == priority }
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(priority.color)
                        .frame(width: 8, height: 8)
                    Text("\(priority.rawValue) Priority")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                }
                ForEach(items) { item in
                    ShoppingItemRow(item: item, currencySymbol: appState.currencySymbol)
                        .contextMenu {
                            Button {
                                appViewModel.toggleShoppingPurchased(item)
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
            }
        }
    }
}

// MARK: - Shopping Project View (for project detail)
struct ShoppingProjectView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddItem = false
    @State private var itemToDelete: ShoppingItem?
    @State private var showDeleteAlert = false

    private var items: [ShoppingItem] { appViewModel.shopping(for: projectId) }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            if items.isEmpty {
                EmptyStateView(icon: "cart", title: "Shopping List Empty",
                               message: "Add items you want to buy.",
                               buttonTitle: "Add Item", action: { showAddItem = true })
            } else {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 10) {
                        ForEach(items) { item in
                            ShoppingItemRow(item: item, currencySymbol: appState.currencySymbol)
                                .contextMenu {
                                    Button { appViewModel.toggleShoppingPurchased(item) } label: {
                                        Label(item.isPurchased ? "Mark Unpurchased" : "Mark Purchased",
                                              systemImage: item.isPurchased ? "xmark.circle" : "checkmark.circle")
                                    }
                                    Button(role: .destructive) {
                                        itemToDelete = item
                                        showDeleteAlert = true
                                    } label: { Label("Delete", systemImage: "trash") }
                                }
                        }
                        Color.clear.frame(height: 80)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
        }
        .navigationTitle("Shopping")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddItem = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddItem) { AddShoppingItemView(projectId: projectId) }
        .alert("Delete Item", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let item = itemToDelete { appViewModel.deleteShoppingItem(item) }
            }
        } message: { Text("Remove this item from your shopping list?") }
    }
}

// MARK: - Shopping Item Row
struct ShoppingItemRow: View {
    let item: ShoppingItem
    let currencySymbol: String
    @EnvironmentObject var appViewModel: AppViewModel

    var body: some View {
        HSCard {
            HStack(spacing: 12) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        appViewModel.toggleShoppingPurchased(item)
                    }
                } label: {
                    Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundColor(item.isPurchased ? .green : .appTextSecondary)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(.appSubheadline())
                        .foregroundColor(item.isPurchased ? .appTextSecondary : .appText)
                        .strikethrough(item.isPurchased)
                    HStack(spacing: 6) {
                        if !item.roomName.isEmpty {
                            Text(item.roomName)
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        if !item.store.isEmpty {
                            Text("·")
                                .foregroundColor(.appTextSecondary)
                                .font(.appCaption())
                            Text(item.store)
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    if item.price > 0 {
                        Text(item.price.currencyFormatted(symbol: currencySymbol))
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.appTerracotta)
                    }
                    Circle()
                        .fill(item.priority.color)
                        .frame(width: 8, height: 8)
                }
            }
        }
    }
}

// MARK: - Add Shopping Item
struct AddShoppingItemView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var roomName = ""
    @State private var price = 0.0
    @State private var store = ""
    @State private var priority: ShoppingPriority = .medium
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
                                FormRow("Item Name") {
                                    HSTextField(placeholder: "e.g. Linen Curtains", text: $name)
                                }
                                FormRow("Room") {
                                    if rooms.isEmpty {
                                        HSTextField(placeholder: "Room name", text: $roomName)
                                    } else {
                                        Picker("Room", selection: $roomName) {
                                            Text("General").tag("")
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
                                FormRow("Price (\(appState.currencySymbol))") {
                                    HSNumberField(placeholder: "0.00", value: $price)
                                }
                                FormRow("Store / Brand") {
                                    HSTextField(placeholder: "e.g. IKEA, Zara Home", text: $store)
                                }
                                FormRow("Priority") {
                                    HStack(spacing: 10) {
                                        ForEach(ShoppingPriority.allCases, id: \.self) { p in
                                            Button {
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                    priority = p
                                                }
                                            } label: {
                                                HStack(spacing: 5) {
                                                    Circle()
                                                        .fill(p.color)
                                                        .frame(width: 8, height: 8)
                                                    Text(p.rawValue)
                                                        .font(.system(size: 13, weight: priority == p ? .semibold : .regular, design: .rounded))
                                                        .foregroundColor(priority == p ? p.color : .appTextSecondary)
                                                }
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 8)
                                                .background(priority == p ? p.color.opacity(0.12) : Color.warmBackground)
                                                .cornerRadius(10)
                                            }
                                        }
                                    }
                                }
                                FormRow("Notes") {
                                    HSTextField(placeholder: "Color, size, link...", text: $notes)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Add to Shopping List", icon: "cart.badge.plus") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty else {
                                showValidationAlert = true
                                return
                            }
                            let item = ShoppingItem(
                                projectId: projectId,
                                name: name.trimmingCharacters(in: .whitespaces),
                                roomName: roomName,
                                price: price,
                                store: store,
                                priority: priority,
                                notes: notes
                            )
                            appViewModel.addShoppingItem(item)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Add Item")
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
                Text("Please enter an item name.")
            }
        }
    }
}
