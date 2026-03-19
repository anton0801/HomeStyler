import SwiftUI

struct LayoutPlannerView: View {
    let room: Room
    @EnvironmentObject var appViewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var items: [LayoutItem] = []
    @State private var selectedItemId: UUID?
    @State private var showAddItem = false
    @State private var showClearAlert = false
    @State private var canvasSize = CGSize(width: 340, height: 400)

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                VStack(spacing: 16) {
                    // Canvas
                    GeometryReader { geo in
                        ZStack {
                            // Room floor
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.appOlive.opacity(0.06))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.appOlive, lineWidth: 2)
                                )
                                .frame(width: canvasSize.width, height: canvasSize.height)

                            // Grid lines
                            GridPattern(size: canvasSize, gridSpacing: 40)
                                .stroke(Color.appOlive.opacity(0.15), lineWidth: 0.5)
                                .frame(width: canvasSize.width, height: canvasSize.height)

                            // Room label
                            VStack {
                                HStack {
                                    Text(room.name)
                                        .font(.appCaption())
                                        .foregroundColor(.appOlive.opacity(0.5))
                                        .padding(8)
                                    Spacer()
                                }
                                Spacer()
                            }
                            .frame(width: canvasSize.width, height: canvasSize.height)

                            // Furniture items
                            ForEach($items) { $item in
                                DraggableLayoutItem(item: $item, isSelected: selectedItemId == item.id) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        selectedItemId = item.id
                                    }
                                }
                                .frame(width: canvasSize.width, height: canvasSize.height)
                            }
                        }
                        .frame(width: canvasSize.width, height: canvasSize.height)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedItemId = nil
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 430)

                    // Selected item controls
                    if let selectedId = selectedItemId,
                       let idx = items.firstIndex(where: { $0.id == selectedId }) {
                        selectedItemControls(idx: idx)
                            .padding(.horizontal, 20)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    // Furniture palette
                    furniturePalette

                    Spacer()
                }
                .padding(.top, 12)
            }
            .navigationTitle("Layout Planner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        saveLayout()
                        dismiss()
                    }
                    .foregroundColor(.appTerracotta)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button {
                            showClearAlert = true
                        } label: {
                            Label("Clear All", systemImage: "trash")
                        }
                        if let selectedId = selectedItemId {
                            Button(role: .destructive) {
                                items.removeAll { $0.id == selectedId }
                                selectedItemId = nil
                            } label: {
                                Label("Remove Selected", systemImage: "minus.circle")
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.appTerracotta)
                    }
                }
            }
            .alert("Clear Layout", isPresented: $showClearAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear All", role: .destructive) {
                    withAnimation { items.removeAll() }
                    selectedItemId = nil
                }
            } message: {
                Text("Remove all furniture from the layout?")
            }
        }
        .onAppear {
            items = appViewModel.layoutItems(for: room.id)
        }
    }

    func selectedItemControls(idx: Int) -> some View {
        HSCard {
            VStack(spacing: 12) {
                HStack {
                    Text(items[idx].type.rawValue)
                        .font(.appSubheadline())
                        .foregroundColor(.appText)
                    Spacer()
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            items.remove(at: idx)
                            selectedItemId = nil
                        }
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Width")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        Slider(value: $items[idx].itemWidth, in: 30...180, step: 5) { _ in }
                            .tint(.appTerracotta)
                        Text("\(Int(items[idx].itemWidth))")
                            .font(.appCaption())
                            .foregroundColor(.appTerracotta)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Height")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                        Slider(value: $items[idx].itemHeight, in: 30...180, step: 5) { _ in }
                            .tint(.appTerracotta)
                        Text("\(Int(items[idx].itemHeight))")
                            .font(.appCaption())
                            .foregroundColor(.appTerracotta)
                    }
                }

                HStack(spacing: 12) {
                    Text("Rotation")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    Slider(value: $items[idx].rotation, in: 0...360, step: 15) { _ in }
                        .tint(.appOlive)
                    Text("\(Int(items[idx].rotation))°")
                        .font(.appCaption())
                        .foregroundColor(.appOlive)
                        .frame(width: 40)
                }
            }
        }
    }

    var furniturePalette: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Add Furniture")
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
                .textCase(.uppercase)
                .tracking(0.5)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(LayoutItemType.allCases, id: \.self) { type in
                        Button {
                            addItem(type: type)
                        } label: {
                            VStack(spacing: 6) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.appTerracotta.opacity(0.1))
                                        .frame(width: 52, height: 44)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color.appTerracotta.opacity(0.3), lineWidth: 1)
                                        )
                                    Image(systemName: type.icon)
                                        .font(.system(size: 20))
                                        .foregroundColor(.appTerracotta)
                                }
                                Text(type.rawValue)
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundColor(.appText)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private func addItem(type: LayoutItemType) {
        let newItem = LayoutItem(
            roomId: room.id,
            type: type,
            x: Double.random(in: 60...280),
            y: Double.random(in: 60...340),
            itemWidth: type.defaultW,
            itemHeight: type.defaultH,
            label: type.rawValue
        )
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            items.append(newItem)
            selectedItemId = newItem.id
        }
    }

    private func saveLayout() {
        // Remove existing layout items for this room
        appViewModel.layoutItems.removeAll { $0.roomId == room.id }
        appViewModel.saveLayoutItems()
        // Add current items
        for item in items {
            appViewModel.layoutItems.append(item)
        }
        appViewModel.saveLayoutItems()
    }
}

// MARK: - Draggable Layout Item
struct DraggableLayoutItem: View {
    @Binding var item: LayoutItem
    let isSelected: Bool
    let onSelect: () -> Void

    @GestureState private var dragOffset: CGSize = .zero
    @State private var position: CGPoint = .zero

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.appTerracotta.opacity(isSelected ? 0.25 : 0.12))
                .frame(width: item.itemWidth, height: item.itemHeight)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isSelected ? Color.appTerracotta : Color.appTerracotta.opacity(0.4),
                                lineWidth: isSelected ? 2 : 1)
                )

            VStack(spacing: 3) {
                Image(systemName: item.type.icon)
                    .font(.system(size: min(item.itemWidth, item.itemHeight) * 0.28))
                    .foregroundColor(.appTerracotta)
                if !item.label.isEmpty && item.itemWidth > 50 {
                    Text(item.label)
                        .font(.system(size: 9, weight: .medium, design: .rounded))
                        .foregroundColor(.appTerracotta)
                        .lineLimit(1)
                }
            }

            if isSelected {
                // Corner handles
                Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                    .font(.system(size: 10))
                    .foregroundColor(.appTerracotta)
                    .padding(3)
                    .background(Circle().fill(Color.white))
                    .offset(x: item.itemWidth / 2 - 8, y: -(item.itemHeight / 2 - 8))
            }
        }
        .rotationEffect(.degrees(item.rotation))
        .position(
            x: item.x + dragOffset.width,
            y: item.y + dragOffset.height
        )
        .gesture(
            DragGesture()
                .updating($dragOffset) { value, state, _ in
                    state = value.translation
                }
                .onEnded { value in
                    item.x += value.translation.width
                    item.y += value.translation.height
                    // Clamp to canvas bounds
                    item.x = max(item.itemWidth / 2, min(340 - item.itemWidth / 2, item.x))
                    item.y = max(item.itemHeight / 2, min(400 - item.itemHeight / 2, item.y))
                }
        )
        .onTapGesture(perform: onSelect)
    }
}

// MARK: - Grid Pattern
struct GridPattern: Shape {
    let size: CGSize
    let gridSpacing: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        var x: CGFloat = gridSpacing
        while x < size.width {
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: size.height))
            x += gridSpacing
        }
        var y: CGFloat = gridSpacing
        while y < size.height {
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: size.width, y: y))
            y += gridSpacing
        }
        return path
    }
}
