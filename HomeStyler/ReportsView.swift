import SwiftUI

struct ReportsView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showShareSheet = false
    @State private var exportText = ""
    @State private var showCopiedToast = false

    private var project: Project? { appViewModel.projects.first { $0.id == projectId } }
    private var rooms: [Room] { appViewModel.rooms(for: projectId) }
    private var furniture: [FurnitureItem] { appViewModel.furniture(for: projectId) }
    private var shopping: [ShoppingItem] { appViewModel.shopping(for: projectId) }
    private var budget: [BudgetEntry] { appViewModel.budget(for: projectId) }
    private var measurements: [MeasurementEntry] { appViewModel.measurements(for: projectId) }
    private var notes: [NoteEntry] { appViewModel.notes(for: projectId) }
    private var ideas: [Idea] { appViewModel.ideas(for: projectId) }

    private var totalSpent: Double { budget.reduce(0) { $0 + $1.amount } }
    private var totalShoppingValue: Double { shopping.filter { !$0.isPurchased }.reduce(0) { $0 + $1.price } }
    private var mostExpensiveFurniture: FurnitureItem? { furniture.max(by: { $0.price < $1.price }) }
    private var purchasedRatio: Double {
        shopping.isEmpty ? 0 : Double(shopping.filter { $0.isPurchased }.count) / Double(shopping.count)
    }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Summary stats
                    summaryGrid
                        .padding(.horizontal, 20)

                    // Furniture by category
                    furnitureByCategoryChart
                        .padding(.horizontal, 20)

                    // Budget by category
                    budgetByCategorySection
                        .padding(.horizontal, 20)

                    // Highlights
                    highlightsSection
                        .padding(.horizontal, 20)

                    // Export
                    exportSection
                        .padding(.horizontal, 20)

                    Color.clear.frame(height: 80)
                }
                .padding(.top, 8)
            }

            // Copied toast
            if showCopiedToast {
                VStack {
                    Spacer()
                    Text("Copied to clipboard!")
                        .font(.appSubheadline())
                        .foregroundColor(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(Color.appOlive)
                        .cornerRadius(20)
                        .shadow(color: Color.appText.opacity(0.2), radius: 10)
                        .padding(.bottom, 100)
                    Spacer(minLength: 0)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(10)
            }
        }
        .navigationTitle("Reports")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    let text = appViewModel.exportProjectAsText(projectId)
                    exportText = text
                    UIPasteboard.general.string = text
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        showCopiedToast = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        withAnimation { showCopiedToast = false }
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.appTerracotta)
                }
            }
        }
    }

    var summaryGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ReportStatCard(icon: "square.grid.2x2", title: "Rooms", value: "\(rooms.count)",
                          subtitle: "Total spaces", color: .appTerracotta)
            ReportStatCard(icon: "sofa", title: "Furniture", value: "\(furniture.count)",
                          subtitle: "\(furniture.filter { $0.isPurchased }.count) purchased", color: .appDustyBlue)
            ReportStatCard(icon: "dollarsign.circle", title: "Total Spent",
                          value: totalSpent.currencyFormatted(symbol: appState.currencySymbol),
                          subtitle: "Budget expenses", color: .appOlive)
            ReportStatCard(icon: "cart", title: "Shopping",
                          value: "\(Int(purchasedRatio * 100))%",
                          subtitle: "\(shopping.filter { $0.isPurchased }.count) of \(shopping.count) done", color: .appSand)
            ReportStatCard(icon: "ruler", title: "Measurements", value: "\(measurements.count)",
                          subtitle: "Room dimensions", color: .appTerracotta)
            ReportStatCard(icon: "lightbulb", title: "Ideas", value: "\(ideas.count)",
                          subtitle: "\(ideas.filter { $0.isFavorite }.count) favorites", color: .appDustyBlue)
        }
    }

    var furnitureByCategoryChart: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Furniture by Category")
                    .font(.appSubheadline())
                    .foregroundColor(.appText)

                let categoryCounts = Dictionary(grouping: furniture, by: { $0.category })
                    .mapValues { $0.count }
                    .sorted { $0.value > $1.value }

                if categoryCounts.isEmpty {
                    Text("No furniture items yet")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                } else {
                    ForEach(categoryCounts, id: \.key) { category, count in
                        HStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(category.color.opacity(0.12))
                                    .frame(width: 32, height: 32)
                                Image(systemName: category.icon)
                                    .font(.system(size: 14))
                                    .foregroundColor(category.color)
                            }
                            Text(category.rawValue)
                                .font(.appBody())
                                .foregroundColor(.appText)
                            Spacer()
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(category.color.opacity(0.12))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(category.color)
                                        .frame(
                                            width: geo.size.width * (CGFloat(count) / CGFloat(max(furniture.count, 1))),
                                            height: 8
                                        )
                                }
                            }
                            .frame(width: 100, height: 8)
                            Text("\(count)")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(.appText)
                                .frame(width: 20, alignment: .trailing)
                        }
                    }
                }
            }
        }
    }

    var budgetByCategorySection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Budget by Category")
                    .font(.appSubheadline())
                    .foregroundColor(.appText)

                let categoryTotals = Dictionary(grouping: budget, by: { $0.category })
                    .mapValues { entries in entries.reduce(0) { $0 + $1.amount } }
                    .sorted { $0.value > $1.value }

                if categoryTotals.isEmpty {
                    Text("No budget entries yet")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                } else {
                    ForEach(categoryTotals, id: \.key) { category, total in
                        HStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(category.color.opacity(0.12))
                                    .frame(width: 32, height: 32)
                                Image(systemName: category.icon)
                                    .font(.system(size: 14))
                                    .foregroundColor(category.color)
                            }
                            Text(category.rawValue)
                                .font(.appBody())
                                .foregroundColor(.appText)
                            Spacer()
                            Text(total.currencyFormatted(symbol: appState.currencySymbol))
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.appTerracotta)
                        }
                    }
                }
            }
        }
    }

    var highlightsSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Highlights")
                    .font(.appSubheadline())
                    .foregroundColor(.appText)

                if let expensive = mostExpensiveFurniture {
                    HighlightRow(
                        icon: "star.fill",
                        color: .appSand,
                        title: "Most Expensive Item",
                        value: "\(expensive.name) — \(expensive.price.currencyFormatted(symbol: appState.currencySymbol))"
                    )
                }

                if !rooms.isEmpty {
                    let largestRoom = rooms.max(by: { $0.area < $1.area })!
                    HighlightRow(
                        icon: "house.fill",
                        color: .appTerracotta,
                        title: "Largest Room",
                        value: "\(largestRoom.name) — \(String(format: "%.0f", largestRoom.area)) m²"
                    )
                }

                HighlightRow(
                    icon: "chart.line.uptrend.xyaxis",
                    color: .appDustyBlue,
                    title: "To-Buy Value",
                    value: totalShoppingValue.currencyFormatted(symbol: appState.currencySymbol)
                )

                if let project = project {
                    let remaining = max(0, project.budget - totalSpent)
                    HighlightRow(
                        icon: "dollarsign.circle.fill",
                        color: .appOlive,
                        title: "Budget Remaining",
                        value: remaining.currencyFormatted(symbol: appState.currencySymbol)
                    )
                }
            }
        }
    }

    var exportSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Export")
                    .font(.appSubheadline())
                    .foregroundColor(.appText)

                Text("Export a text summary of your project including rooms, furniture, and budget.")
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)

                HSButton("Copy Summary to Clipboard", icon: "doc.on.clipboard") {
                    let text = appViewModel.exportProjectAsText(projectId)
                    UIPasteboard.general.string = text
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        showCopiedToast = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        withAnimation { showCopiedToast = false }
                    }
                }
            }
        }
    }
}

// MARK: - Report Stat Card
struct ReportStatCard: View {
    let icon: String
    let title: String
    let value: String
    let subtitle: String
    let color: Color

    var body: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 38, height: 38)
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(color)
                }
                Text(value)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundColor(.appText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(.appText)
                Text(subtitle)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
            }
        }
    }
}

// MARK: - Highlight Row
struct HighlightRow: View {
    let icon: String
    let color: Color
    let title: String
    let value: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.appCaption())
                    .foregroundColor(.appTextSecondary)
                Text(value)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.appText)
            }
            Spacer()
        }
    }
}
