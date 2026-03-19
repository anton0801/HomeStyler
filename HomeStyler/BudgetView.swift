import SwiftUI

// MARK: - Budget Tab View
struct BudgetView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddEntry = false
    @State private var entryToDelete: BudgetEntry?
    @State private var showDeleteAlert = false

    private var projectId: UUID? { appViewModel.selectedProjectId }
    private var project: Project? { appViewModel.selectedProject }
    private var entries: [BudgetEntry] {
        guard let pid = projectId else { return [] }
        return appViewModel.budget(for: pid)
    }
    private var totalSpent: Double { entries.reduce(0) { $0 + $1.amount } }
    private var remaining: Double { max(0, (project?.budget ?? 0) - totalSpent) }

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                if let project = project {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 20) {
                            // Budget overview
                            budgetOverview(project)
                                .padding(.horizontal, 20)

                            // Category breakdown
                            categoryBreakdown
                                .padding(.horizontal, 20)

                            // Entries list
                            entriesSection
                                .padding(.horizontal, 20)

                            Color.clear.frame(height: 80)
                        }
                        .padding(.top, 8)
                    }
                } else {
                    EmptyStateView(
                        icon: "chart.pie",
                        title: "No Project Selected",
                        message: "Select or create a project to track your budget."
                    )
                }
            }
            .navigationTitle("Budget")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddEntry = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                            .foregroundColor(.appTerracotta)
                    }
                }
            }
            .sheet(isPresented: $showAddEntry) {
                if let pid = projectId {
                    AddBudgetEntryView(projectId: pid)
                }
            }
            .alert("Delete Entry", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let entry = entryToDelete {
                        appViewModel.deleteBudgetEntry(entry)
                    }
                }
            } message: {
                Text("Remove this budget entry?")
            }
        }
    }

    func budgetOverview(_ project: Project) -> some View {
        HSCard {
            VStack(spacing: 16) {
                // Donut chart style overview
                ZStack {
                    // Background ring
                    Circle()
                        .stroke(Color.appTerracotta.opacity(0.12), lineWidth: 18)
                        .frame(width: 140, height: 140)

                    // Progress ring
                    let progress = project.budget > 0 ? min(totalSpent / project.budget, 1.0) : 0
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            LinearGradient(
                                colors: [Color.appTerracotta, Color.appSand],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 18, lineCap: .round)
                        )
                        .frame(width: 140, height: 140)
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 2) {
                        Text("\(Int(min(totalSpent / max(project.budget, 1), 1) * 100))%")
                            .font(.system(size: 28, weight: .heavy, design: .rounded))
                            .foregroundColor(.appText)
                        Text("Used")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                }
                .frame(maxWidth: .infinity)

                HStack(spacing: 0) {
                    BudgetStatView(label: "Budget",
                                  value: project.budget.currencyFormatted(symbol: appState.currencySymbol),
                                  color: .appText)
                    Divider().frame(height: 40)
                    BudgetStatView(label: "Spent",
                                  value: totalSpent.currencyFormatted(symbol: appState.currencySymbol),
                                  color: .appTerracotta)
                    Divider().frame(height: 40)
                    BudgetStatView(label: "Left",
                                  value: remaining.currencyFormatted(symbol: appState.currencySymbol),
                                  color: .appOlive)
                }
            }
        }
    }

    var categoryBreakdown: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("By Category")
                    .font(.appSubheadline())
                    .foregroundColor(.appText)

                ForEach(BudgetCategory.allCases, id: \.self) { category in
                    let catTotal = entries.filter { $0.category == category }.reduce(0) { $0 + $1.amount }
                    if catTotal > 0 {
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
                            Text(catTotal.currencyFormatted(symbol: appState.currencySymbol))
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.appTerracotta)
                        }

                        if project?.budget ?? 0 > 0 {
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(category.color.opacity(0.12))
                                        .frame(height: 4)
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(category.color)
                                        .frame(width: geo.size.width * (catTotal / max(project!.budget, 1)), height: 4)
                                }
                            }
                            .frame(height: 4)
                        }
                    }
                }
            }
        }
    }

    var entriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "All Expenses")

            if entries.isEmpty {
                HSCard {
                    EmptyStateView(icon: "dollarsign.circle",
                                  title: "No Expenses",
                                  message: "Track your spending by adding budget entries.",
                                  buttonTitle: "Add Expense",
                                  action: { showAddEntry = true })
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(entries.sorted { $0.date > $1.date }) { entry in
                        BudgetEntryRow(entry: entry, currencySymbol: appState.currencySymbol)
                            .contextMenu {
                                Button(role: .destructive) {
                                    entryToDelete = entry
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
}

// MARK: - Budget Project View (from project detail)
struct BudgetProjectView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showAddEntry = false
    @State private var entryToDelete: BudgetEntry?
    @State private var showDeleteAlert = false

    private var entries: [BudgetEntry] { appViewModel.budget(for: projectId) }
    private var totalSpent: Double { entries.reduce(0) { $0 + $1.amount } }

    var body: some View {
        ZStack {
            Color.warmBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    ForEach(entries.sorted { $0.date > $1.date }) { entry in
                        BudgetEntryRow(entry: entry, currencySymbol: appState.currencySymbol)
                            .contextMenu {
                                Button(role: .destructive) {
                                    entryToDelete = entry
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
        .navigationTitle("Budget — \(totalSpent.currencyFormatted(symbol: appState.currencySymbol))")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddEntry = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.appTerracotta)
                }
            }
        }
        .sheet(isPresented: $showAddEntry) { AddBudgetEntryView(projectId: projectId) }
        .alert("Delete Entry", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let entry = entryToDelete { appViewModel.deleteBudgetEntry(entry) }
            }
        } message: { Text("Remove this budget entry?") }
    }
}

// MARK: - Budget Entry Row
struct BudgetEntryRow: View {
    let entry: BudgetEntry
    let currencySymbol: String

    var body: some View {
        HSCard {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(entry.category.color.opacity(0.12))
                        .frame(width: 42, height: 42)
                    Image(systemName: entry.category.icon)
                        .font(.system(size: 18))
                        .foregroundColor(entry.category.color)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(entry.name)
                        .font(.appSubheadline())
                        .foregroundColor(.appText)
                    HStack(spacing: 6) {
                        CategoryBadge(text: entry.category.rawValue, color: entry.category.color)
                        Text(entry.date.appFormatted())
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                }
                Spacer()
                Text(entry.amount.currencyFormatted(symbol: currencySymbol))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.appTerracotta)
            }
        }
    }
}

// MARK: - Add Budget Entry
struct AddBudgetEntryView: View {
    let projectId: UUID
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var category: BudgetCategory = .furniture
    @State private var amount = 0.0
    @State private var date = Date()
    @State private var showValidationAlert = false

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Category selector
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(BudgetCategory.allCases, id: \.self) { cat in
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
                                FormRow("Description") {
                                    HSTextField(placeholder: "e.g. Corner sofa from IKEA", text: $name)
                                }
                                FormRow("Amount (\(appState.currencySymbol))") {
                                    HSNumberField(placeholder: "0.00", value: $amount)
                                }
                                FormRow("Date") {
                                    DatePicker("Date", selection: $date, displayedComponents: .date)
                                        .datePickerStyle(CompactDatePickerStyle())
                                        .labelsHidden()
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                        .background(Color.warmBackground)
                                        .cornerRadius(12)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        HSButton("Add Expense", icon: "plus.circle.fill") {
                            guard !name.trimmingCharacters(in: .whitespaces).isEmpty && amount > 0 else {
                                showValidationAlert = true
                                return
                            }
                            let entry = BudgetEntry(
                                projectId: projectId,
                                name: name.trimmingCharacters(in: .whitespaces),
                                category: category,
                                amount: amount,
                                date: date
                            )
                            appViewModel.addBudgetEntry(entry)
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Add Expense")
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
                Text("Please enter a description and amount.")
            }
        }
    }
}
