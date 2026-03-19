import SwiftUI
import UserNotifications

struct SettingsView: View {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var appState: AppState
    @State private var showClearDataAlert = false
    @State private var showClearedToast = false
    @State private var showNotificationPermissionAlert = false
    @State private var notificationPermissionMessage = ""

    var body: some View {
        NavigationView {
            ZStack {
                Color.warmBackground.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // App header
                        appHeaderCard

                        // Appearance
                        appearanceSection

                        // Currency & Units
                        currencyUnitsSection

                        // Notifications
                        notificationsSection

                        // Data
                        dataSection

                        // About
                        aboutSection

                        Color.clear.frame(height: 80)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .alert("Clear All Data", isPresented: $showClearDataAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear Everything", role: .destructive) {
                    appViewModel.clearAllData()
                    withAnimation { showClearedToast = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                        withAnimation { showClearedToast = false }
                    }
                }
            } message: {
                Text("This will permanently delete all projects, rooms, furniture, and all other data. This cannot be undone.")
            }
            .alert("Notifications", isPresented: $showNotificationPermissionAlert) {
                Button("OK") {}
            } message: {
                Text(notificationPermissionMessage)
            }
            .overlay(
                Group {
                    if showClearedToast {
                        VStack {
                            Spacer()
                            Text("All data cleared")
                                .font(.appSubheadline())
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Color.appOlive)
                                .cornerRadius(20)
                                .padding(.bottom, 100)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            )
        }
    }

    // MARK: - App Header
    var appHeaderCard: some View {
        HSCard {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [Color.appTerracotta, Color.appSand],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 64, height: 64)
                    Image(systemName: "house.fill")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(.white)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Home Styler")
                        .font(.appHeadline())
                        .foregroundColor(.appText)
                    Text("Interior Planning App")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                    Text("Version 1.0")
                        .font(.appCaption())
                        .foregroundColor(.appTextSecondary)
                }
                Spacer()
            }
        }
    }

    // MARK: - Appearance Section
    var appearanceSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Appearance")

                VStack(spacing: 8) {
                    ForEach(AppTheme.allCases, id: \.self) { theme in
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                appState.theme = theme
                            }
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(themeColor(theme).opacity(0.12))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: theme.icon)
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(themeColor(theme))
                                }
                                Text(theme.rawValue)
                                    .font(.appBody())
                                    .foregroundColor(.appText)
                                Spacer()
                                if appState.theme == theme {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(.appTerracotta)
                                } else {
                                    Circle()
                                        .stroke(Color.appTextSecondary.opacity(0.3), lineWidth: 1.5)
                                        .frame(width: 22, height: 22)
                                }
                            }
                            .padding(.vertical, 4)
                        }

                        if theme != AppTheme.allCases.last {
                            Divider()
                        }
                    }
                }
            }
        }
    }

    func themeColor(_ theme: AppTheme) -> Color {
        switch theme {
        case .light: return .appSand
        case .dark: return .appDustyBlue
        case .system: return .appOlive
        }
    }

    // MARK: - Currency & Units Section
    var currencyUnitsSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Currency & Units")

                FormRow("Currency") {
                    Picker("Currency", selection: $appState.currency) {
                        Text("$ USD").tag("USD")
                        Text("€ EUR").tag("EUR")
                        Text("£ GBP").tag("GBP")
                        Text("₽ RUB").tag("RUB")
                        Text("¥ JPY").tag("JPY")
                    }
                    .pickerStyle(MenuPickerStyle())
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(Color.warmBackground)
                    .cornerRadius(12)
                    .tint(.appTerracotta)
                }

                Divider()

                FormRow("Measurement Units") {
                    Picker("Units", selection: $appState.unitSystem) {
                        ForEach(UnitSystem.allCases, id: \.self) { system in
                            Text(system.rawValue).tag(system)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
            }
        }
    }

    // MARK: - Notifications Section
    var notificationsSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Notifications")

                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Enable Notifications")
                            .font(.appBody())
                            .foregroundColor(.appText)
                        Text("Weekly reminders to update your project")
                            .font(.appCaption())
                            .foregroundColor(.appTextSecondary)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { appState.notificationsEnabled },
                        set: { newValue in
                            if newValue {
                                appState.requestNotificationPermission { granted in
                                    if granted {
                                        appState.notificationsEnabled = true
                                        appState.scheduleWeeklyReminder()
                                        notificationPermissionMessage = "Weekly reminders are scheduled for every Monday at 10:00 AM."
                                    } else {
                                        appState.notificationsEnabled = false
                                        notificationPermissionMessage = "Please enable notifications in iOS Settings > Home Styler > Notifications."
                                    }
                                    showNotificationPermissionAlert = true
                                }
                            } else {
                                appState.notificationsEnabled = false
                                appState.cancelAllNotifications()
                            }
                        }
                    ))
                    .toggleStyle(SwitchToggleStyle(tint: .appTerracotta))
                }

                if appState.notificationsEnabled {
                    Divider()

                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Budget Alerts")
                                .font(.appBody())
                                .foregroundColor(.appText)
                            Text("Alert when budget is 80% or more used")
                                .font(.appCaption())
                                .foregroundColor(.appTextSecondary)
                        }
                        Spacer()
                        Toggle("", isOn: $appState.budgetAlerts)
                            .toggleStyle(SwitchToggleStyle(tint: .appTerracotta))
                            .onChange(of: appState.budgetAlerts) { _ in
                                if appState.notificationsEnabled {
                                    appState.scheduleWeeklyReminder()
                                }
                            }
                    }
                }
            }
        }
    }

    // MARK: - Data Section
    var dataSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: "Data")

                // Stats
                HStack(spacing: 20) {
                    DataStatView(value: "\(appViewModel.projects.count)", label: "Projects")
                    DataStatView(value: "\(appViewModel.rooms.count)", label: "Rooms")
                    DataStatView(value: "\(appViewModel.furnitureItems.count)", label: "Items")
                    DataStatView(value: "\(appViewModel.budgetEntries.count)", label: "Expenses")
                }

                Divider()

                Button {
                    showClearDataAlert = true
                } label: {
                    HStack {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 16))
                        Text("Clear All Data")
                            .font(.appBody())
                    }
                    .foregroundColor(.red)
                }
            }
        }
    }

    // MARK: - About Section
    var aboutSection: some View {
        HSCard {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader(title: "About")

                SettingsRow(icon: "house.fill", title: "Home Styler", value: "v1.0",
                           iconColor: .appTerracotta)
                Divider()
                SettingsRow(icon: "iphone", title: "Platform", value: "iOS 15+",
                           iconColor: .appDustyBlue)
                Divider()
                SettingsRow(icon: "paintpalette.fill", title: "Design System", value: "Custom",
                           iconColor: .appOlive)
                Divider()
                SettingsRow(icon: "server.rack", title: "Storage", value: "On-device",
                           iconColor: .appSand)
            }
        }
    }
}

// MARK: - Settings Row
struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String
    let iconColor: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(iconColor)
            }
            Text(title)
                .font(.appBody())
                .foregroundColor(.appText)
            Spacer()
            Text(value)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
    }
}

// MARK: - Data Stat View
struct DataStatView: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(.appText)
            Text(label)
                .font(.appCaption())
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
