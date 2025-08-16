//
//  ContentView.swift
//  Income Calculator
//
//  Created by Thomas Gould on 5/4/25.
//

import SwiftUI

struct IncomeSource: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var type: IncomeType
    var hoursPerWeek: Double
    var taxRate: Double // Add tax rate for income source
}

enum IncomeType: String, CaseIterable, Identifiable, Codable {
    case hourly = "Hourly"
    case weekly = "Weekly"  // Add weekly type
    case monthly = "Monthly"
    case yearly = "Yearly"
    
    var id: String { self.rawValue }
}

// Modern UI color theme
struct AppTheme {
    static func primaryGradient(isDark: Bool) -> LinearGradient {
        LinearGradient(
            colors: isDark ? [Color(hex: "4f46e5"), Color(hex: "7c3aed")] : [Color(hex: "6366f1"), Color(hex: "8b5cf6")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static func secondaryColor(isDark: Bool) -> Color {
        isDark ? Color(hex: "ec4899") : Color(hex: "f472b6")
    }
    
    static func backgroundColor(isDark: Bool) -> Color {
        isDark ? Color(hex: "0f172a") : Color(hex: "f8fafc")
    }
    
    static func cardBackground(isDark: Bool) -> Color {
        isDark ? Color(hex: "1e293b") : Color.white
    }
    
    static func textPrimary(isDark: Bool) -> Color {
        isDark ? Color(hex: "f1f5f9") : Color(hex: "1e293b")
    }
    
    static func textSecondary(isDark: Bool) -> Color {
        isDark ? Color(hex: "94a3b8") : Color(hex: "64748b")
    }
    
    static let success = Color(hex: "22c55e")
    static let warning = Color(hex: "f59e0b")
    static let danger = Color(hex: "ef4444")
}

struct CardModifier: ViewModifier {
    let isDark: Bool
    
    func body(content: Content) -> some View {
        content
            .padding()
            .background(AppTheme.cardBackground(isDark: isDark))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "6366f1"),
                                Color(hex: "8b5cf6"),
                                Color(hex: "f472b6"),
                                Color(hex: "22c55e"),
                                Color(hex: "f59e0b")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
    }
}

struct TimePeriodModifier: ViewModifier {
    let isDark: Bool
    
    func body(content: Content) -> some View {
        content
            .padding()
            .background(AppTheme.cardBackground(isDark: isDark))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "6366f1"),
                                Color(hex: "f59e0b")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.0
                    )
            )
            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func card(isDark: Bool) -> some View {
        self.modifier(CardModifier(isDark: isDark))
    }
    
    func timePeriodCard(isDark: Bool) -> some View {
        self.modifier(TimePeriodModifier(isDark: isDark))
    }
    
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

struct ContentView: View {
    @State private var showResults: Bool = false // Tracks whether to show results
    @State private var selectedTab: Int = 0 // Tracks the selected tab (Income or Expenses)
    @State private var showingAddIncome: Bool = false // Controls the Add Income modal visibility
    @State private var editingIncomeSource: IncomeSource? // Tracks the income source being edited
    @State private var defaultTaxRate: String = "9.37" // Default tax rate for new income sources
    @FocusState private var isTextFieldFocused: Bool // Tracks whether a text field is focused
    @State private var incomeSources: [IncomeSource] = [] // List of income sources
    @State private var selectedTimePeriod: TimePeriod = .all // Selected time period for calculations
    @State private var selectedSourceIDs: Set<UUID> = [] // Tracks selected income sources
    @State private var showSourceFilter: Bool = false // Controls the visibility of the source filter
    @State private var isDarkMode: Bool = false // Tracks whether dark mode is enabled

    enum TimePeriod: String, CaseIterable {
        case yearly = "Yearly"
        case monthly = "Monthly"
        case weekly = "Weekly" // Weekly option for time period
        case hourly = "Hourly"
        case all = "All"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Main content area switches between Income and Expenses tabs
            if selectedTab == 0 {
                incomeTabContent
            } else {
                expensesTabContent
            }
            
            // Custom bottom navigation bar
            customBottomNavigationBar
        }
        .background(AppTheme.backgroundColor(isDark: isDarkMode)) // Sets the background color based on theme
        .ignoresSafeArea(.keyboard, edges: .bottom) // Ignores the keyboard and bottom safe area
    }

    var incomeTabContent: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundColor(isDark: isDarkMode).ignoresSafeArea() // Background color
                
                VStack(alignment: .leading) {
                    // Title header
                    Text("Income Calculator")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                        .padding(.horizontal)
                        .padding(.top)
                    
                    ScrollView {
                        VStack(spacing: 16) {
                            // Income Sources Card
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Label("Income Sources", systemImage: "dollarsign.circle.fill")
                                        .font(.headline)
                                        .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                                    Spacer()
                                    Button(action: {
                                        showingAddIncome = true // Opens Add Income modal
                                    }) {
                                        Label("Add", systemImage: "plus.circle.fill")
                                            .font(.subheadline.bold())
                                            .foregroundColor(AppTheme.secondaryColor(isDark: isDarkMode))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }

                                Divider() // Separator line
                                
                                if incomeSources.isEmpty {
                                    // Placeholder when no income sources are added
                                    HStack {
                                        Spacer()
                                        VStack(spacing: 8) {
                                            Image(systemName: "banknote")
                                                .font(.system(size: 40))
                                                .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode).opacity(0.5))
                                            Text("Add your first income source")
                                                .font(.subheadline)
                                                .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                                        }
                                        .padding(.vertical, 20)
                                        Spacer()
                                    }
                                } else {
                                    // List of income sources
                                    ForEach(incomeSources) { source in
                                        IncomeSourceRow(
                                            source: source,
                                            isDarkMode: isDarkMode,
                                            onTap: {
                                                editingIncomeSource = source // Opens Edit Income modal
                                            }
                                        )
                                        
                                        if source.id != incomeSources.last?.id {
                                            Divider() // Separator between rows
                                        }
                                    }
                                    .onDelete(perform: deleteIncomeSource) // Enables swipe-to-delete
                                }
                            }
                            .card(isDark: isDarkMode) // Applies card styling
                            
                            if !incomeSources.isEmpty {
                                // Filter Section
                                sourceFilterSection
                                
                                if selectedSourceIDs.isEmpty {
                                    emptySelectionView // Placeholder when no sources are selected
                                } else {
                                    // Currently showing section
                                    currentlyShowingSection
                                    
                                    // Financial Summary
                                    incomeSummaryView
                                    
                                    // Time Period Toggle
                                    timePeriodToggleSection
                                    
                                    // Income Details Based on Selected Period
                                    if selectedTimePeriod == .all || selectedTimePeriod == .yearly {
                                        yearlyIncomeSection
                                    }
                                    
                                    if selectedTimePeriod == .all || selectedTimePeriod == .monthly {
                                        monthlyIncomeSection
                                    }
                                    
                                    if selectedTimePeriod == .all || selectedTimePeriod == .weekly {
                                        weeklyIncomeSection
                                    }
                                    
                                    if selectedTimePeriod == .all || selectedTimePeriod == .hourly {
                                        hourlyIncomeSection
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(AppTheme.backgroundColor(isDark: isDarkMode))
        }
        .onAppear {
            configureNavigationBarAppearance() // Configures the navigation bar appearance
            loadSavedData() // Loads saved income sources
        }
        .onChange(of: isDarkMode) { _, _ in
            configureNavigationBarAppearance() // Updates navigation bar when theme changes
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isTextFieldFocused = false // Dismisses the keyboard
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
        // Use simultaneousGesture so taps on rows still work while dismissing the keyboard
        .simultaneousGesture(
            TapGesture().onEnded {
                isTextFieldFocused = false
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }, including: .subviews
        )
        .sheet(isPresented: $showingAddIncome) {
            AddIncomeView(
                isPresented: $showingAddIncome,
                incomeSources: $incomeSources,
                defaultTaxRate: defaultTaxRate
            )
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
        .sheet(item: $editingIncomeSource) { source in
            EditIncomeView(
                isPresented: Binding(
                    get: { editingIncomeSource != nil },
                    set: { if !$0 { editingIncomeSource = nil } }
                ),
                incomeSources: $incomeSources,
                sourceToEdit: source
            )
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
    
    var expensesTabContent: some View {
        NavigationView {
            ExpensesView(expenseTracker: SimpleExpenseTracker(), isDarkMode: $isDarkMode)
        }
    }
    
    var customBottomNavigationBar: some View {
    VStack(spacing: 0) {
        // Top divider line
        
        // Tab Bar content
        HStack(spacing: 0) {
            // Income Tab
            VStack(spacing: 4) {
                Image(systemName: "dollarsign.circle")
                    .font(.title2)
                    .foregroundColor(selectedTab == 0 ? AppTheme.secondaryColor(isDark: isDarkMode) : AppTheme.textSecondary(isDark: isDarkMode))
                
                Text("Income")
                    .font(.caption)
                    .foregroundColor(selectedTab == 0 ? AppTheme.secondaryColor(isDark: isDarkMode) : AppTheme.textSecondary(isDark: isDarkMode))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
            .onTapGesture {
                selectedTab = 0
            }
            
            // Dark Mode Toggle in the center
            VStack(spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: "sun.max.fill")
                        .foregroundColor(isDarkMode ? AppTheme.textSecondary(isDark: isDarkMode) : .orange)
                        .font(.caption)
                    
                    Toggle("", isOn: $isDarkMode)
                        .toggleStyle(SwitchToggleStyle(tint: AppTheme.secondaryColor(isDark: isDarkMode)))
                        .scaleEffect(0.8)
                    
                    Image(systemName: "moon.fill")
                        .foregroundColor(isDarkMode ? .blue : AppTheme.textSecondary(isDark: isDarkMode))
                        .font(.caption)
                }
                
                Text("Theme")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            
            // Expenses Tab
            VStack(spacing: 4) {
                Image(systemName: "creditcard")
                    .font(.title2)
                    .foregroundColor(selectedTab == 1 ? AppTheme.secondaryColor(isDark: isDarkMode) : AppTheme.textSecondary(isDark: isDarkMode))
                
                Text("Expenses")
                    .font(.caption)
                    .foregroundColor(selectedTab == 1 ? AppTheme.secondaryColor(isDark: isDarkMode) : AppTheme.textSecondary(isDark: isDarkMode))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
            .onTapGesture {
                selectedTab = 1
            }
        }
        .padding(.horizontal, 0)
        .padding(.top, 0)
        .padding(.bottom, 0) // Change this line - remove dynamic safe area
        .background(AppTheme.cardBackground(isDark: isDarkMode))
    }
    .background(AppTheme.cardBackground(isDark: isDarkMode))
    // Remove .edgesIgnoringSafeArea(.bottom) completely
}
    
    func configureNavigationBarAppearance() {
        let standardAppearance = UINavigationBarAppearance()
        let compactAppearance = UINavigationBarAppearance()
        let scrollEdgeAppearance = UINavigationBarAppearance()
        
        if isDarkMode {
            // Configure for dark mode
            standardAppearance.configureWithOpaqueBackground()
            standardAppearance.backgroundColor = UIColor(Color(hex: "1e293b"))
            standardAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            standardAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            
            compactAppearance.configureWithOpaqueBackground()
            compactAppearance.backgroundColor = UIColor(Color(hex: "1e293b"))
            compactAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            compactAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
            
            scrollEdgeAppearance.configureWithOpaqueBackground()
            scrollEdgeAppearance.backgroundColor = UIColor(Color(hex: "1e293b"))
            scrollEdgeAppearance.titleTextAttributes = [.foregroundColor: UIColor.white]
            scrollEdgeAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]
        } else {
            // Configure for light mode
            standardAppearance.configureWithDefaultBackground()
            compactAppearance.configureWithDefaultBackground()
            scrollEdgeAppearance.configureWithDefaultBackground()
        }
        
        UINavigationBar.appearance().standardAppearance = standardAppearance
        UINavigationBar.appearance().compactAppearance = compactAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = scrollEdgeAppearance
        
        // Force immediate update
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                for window in windowScene.windows {
                    window.rootViewController?.setNeedsStatusBarAppearanceUpdate()
                }
            }
        }
    }
    
    private func configureTabBarAppearance() {
        let tabBarAppearance = UITabBarAppearance()
        if isDarkMode {
            tabBarAppearance.configureWithOpaqueBackground()
            tabBarAppearance.backgroundColor = UIColor(Color(hex: "1e293b"))
            
            // Unselected tab items
            tabBarAppearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color(hex: "94a3b8"))
            tabBarAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor(Color(hex: "94a3b8"))
            ]
            
            // Selected tab items
            tabBarAppearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color(hex: "f472b6"))
            tabBarAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor(Color(hex: "f472b6"))
            ]
        } else {
            tabBarAppearance.configureWithDefaultBackground()
            tabBarAppearance.backgroundColor = UIColor.systemBackground
            
            // Use system defaults for light mode
            tabBarAppearance.stackedLayoutAppearance.normal.iconColor = UIColor.systemGray
            tabBarAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [
                .foregroundColor: UIColor.systemGray
            ]
            
            tabBarAppearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemBlue
            tabBarAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [
                .foregroundColor: UIColor.systemBlue
            ]
        }
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }
    
    var sourceFilterSection: some View {
        // Call validation before rendering to ensure clean state
        let _ = validateSelectedIDs()
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Filter Income Sources", systemImage: "line.3.horizontal.decrease.circle.fill")
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                
                Spacer()
                
                Text("\(selectedSourceIDs.count)/\(incomeSources.count)")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(AppTheme.secondaryColor(isDark: isDarkMode).opacity(0.2))
                    .cornerRadius(12)
                
                Image(systemName: showSourceFilter ? "chevron.up" : "chevron.down")
                    .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
            }
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring()) {
                    showSourceFilter.toggle()
                }
            }
            
            if showSourceFilter {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(incomeSources) { source in
                        HStack {
                            Text(source.name)
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                            
                            Spacer()
                            
                            Toggle("", isOn: Binding(
                                get: { selectedSourceIDs.contains(source.id) },
                                set: { isOn in
                                    withAnimation {
                                        if isOn {
                                            selectedSourceIDs.insert(source.id)
                                        } else {
                                            selectedSourceIDs.remove(source.id)
                                        }
                                    }
                            }
                        ))
                        .toggleStyle(SwitchToggleStyle(tint: AppTheme.secondaryColor(isDark: isDarkMode)))
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation {
                            if selectedSourceIDs.contains(source.id) {
                                selectedSourceIDs.remove(source.id)
                            } else {
                                selectedSourceIDs.insert(source.id)
                            }
                        }
                    }
                }
            }
            .padding(.top, 8)
        }
    }
    .padding()
    .background(AppTheme.cardBackground(isDark: isDarkMode))
    .cornerRadius(16)
    .shadow(color: Color.black.opacity(isDarkMode ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
    .animation(.spring(), value: showSourceFilter)
}

var emptySelectionView: some View {
    VStack(spacing: 20) {
        Image(systemName: "exclamationmark.triangle.fill")
            .font(.system(size: 40))
            .foregroundColor(AppTheme.warning)
        
        Text("Please select at least one income source to see calculations")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
            .multilineTextAlignment(.center)
    }
    .frame(maxWidth: .infinity)
    .padding()
    .background(AppTheme.cardBackground(isDark: isDarkMode))
    .cornerRadius(16)
    .shadow(color: Color.black.opacity(isDarkMode ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
}

var currentlyShowingSection: some View {
    let selectedSources = incomeSources.filter { selectedSourceIDs.contains($0.id) }
    
    return VStack(alignment: .leading, spacing: 12) {
        Label("Currently Showing", systemImage: "eye.fill")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        Text(selectedSources.map { $0.name }.joined(separator: ", "))
            .font(.subheadline)
            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
            .padding()
            .background(AppTheme.backgroundColor(isDark: isDarkMode))
            .cornerRadius(8)
    }
    .padding()
    .background(AppTheme.cardBackground(isDark: isDarkMode))
    .cornerRadius(16)
    .shadow(color: Color.black.opacity(isDarkMode ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
}

var incomeSummaryView: some View {
    let calculationResult = calculateTotalIncome()
    // Sum of saved monthly expenses
    let expensesTotal = DataManager.shared.loadSimpleExpenses().reduce(0.0) { $0 + $1.amount }
    let leftover = calculationResult.monthly.net - expensesTotal
    
    return VStack(alignment: .leading, spacing: 16) {
        Label("Income Summary", systemImage: "chart.pie.fill")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        VStack(spacing: 20) {
            // Net + Left Over Summary
            HStack(spacing: 20) {
                // Net Income (After Taxes)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .foregroundColor(AppTheme.success)
                        Text("Net Income")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                    }
                    Text("$\(String(format: "%.0f", calculationResult.monthly.net))")
                        .font(.title3.bold())
                        .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(AppTheme.success.opacity(0.1))
                .cornerRadius(12)

                // Left Over (Net - Expenses)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: leftover >= 0 ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                            .foregroundColor(leftover >= 0 ? AppTheme.success : AppTheme.danger)
                        Text("Difference")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                    }
                    Text("$\(String(format: "%.0f", leftover))")
                        .font(.title3.bold())
                        .foregroundColor(leftover >= 0 ? AppTheme.textPrimary(isDark: isDarkMode) : AppTheme.danger)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background((leftover >= 0 ? AppTheme.secondaryColor(isDark: isDarkMode) : AppTheme.danger).opacity(0.1))
                .cornerRadius(12)
            }
        }
    }
    .padding()
    .background(AppTheme.cardBackground(isDark: isDarkMode))
    .cornerRadius(16)
    .shadow(color: Color.black.opacity(isDarkMode ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
}

var timePeriodToggleSection: some View {
    VStack(alignment: .leading, spacing: 12) {
        Label("Time Period", systemImage: "clock.fill")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        Picker("View Period", selection: $selectedTimePeriod) {
            ForEach(TimePeriod.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
    }
    .timePeriodCard(isDark: isDarkMode)
}

var yearlyIncomeSection: some View {
    let calculationResult = calculateTotalIncome()
    let expensesMonthly = DataManager.shared.loadSimpleExpenses().reduce(0.0) { $0 + $1.amount }
    let yearlyExpenses = expensesMonthly * 12
    let yearlyDiff = calculationResult.yearly.net - yearlyExpenses
    
    return VStack(alignment: .leading, spacing: 12) {
        Label("Yearly Summary", systemImage: "calendar")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        IncomeDetailRow(title: "Gross Income", value: calculationResult.yearly.gross, isDark: isDarkMode)
        IncomeDetailRow(title: "Net Income", value: calculationResult.yearly.net, isDark: isDarkMode)
        IncomeDetailRow(title: "Difference", value: yearlyDiff, valueColor: yearlyDiff >= 0 ? nil : AppTheme.danger, isDark: isDarkMode)
    }
    .timePeriodCard(isDark: isDarkMode)
    .transition(.opacity.combined(with: .move(edge: .bottom)))
}

var monthlyIncomeSection: some View {
    let calculationResult = calculateTotalIncome()
    let expensesMonthly = DataManager.shared.loadSimpleExpenses().reduce(0.0) { $0 + $1.amount }
    let monthlyDiff = calculationResult.monthly.net - expensesMonthly
    
    return VStack(alignment: .leading, spacing: 12) {
        Label("Monthly Summary", systemImage: "calendar.badge.clock")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        IncomeDetailRow(title: "Gross Income", value: calculationResult.monthly.gross, isDark: isDarkMode)
        IncomeDetailRow(title: "Net Income", value: calculationResult.monthly.net, isDark: isDarkMode)
        IncomeDetailRow(title: "Difference", value: monthlyDiff, valueColor: monthlyDiff >= 0 ? nil : AppTheme.danger, isDark: isDarkMode)
    }
    .timePeriodCard(isDark: isDarkMode)
    .transition(.opacity.combined(with: .move(edge: .bottom)))
}

var weeklyIncomeSection: some View {
    let calculationResult = calculateTotalIncome()
    let expensesMonthly = DataManager.shared.loadSimpleExpenses().reduce(0.0) { $0 + $1.amount }
    let weeklyExpenses = (expensesMonthly * 12) / 52
    let weeklyDiff = calculationResult.weekly.net - weeklyExpenses
    
    return VStack(alignment: .leading, spacing: 12) {
        Label("Weekly Summary", systemImage: "calendar.badge.clock")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        IncomeDetailRow(title: "Gross Income", value: calculationResult.weekly.gross, isDark: isDarkMode)
        IncomeDetailRow(title: "Net Income", value: calculationResult.weekly.net, isDark: isDarkMode)
        IncomeDetailRow(title: "Difference", value: weeklyDiff, valueColor: weeklyDiff >= 0 ? nil : AppTheme.danger, isDark: isDarkMode)
    }
    .timePeriodCard(isDark: isDarkMode)
    .transition(.opacity.combined(with: .move(edge: .bottom)))
}

var hourlyIncomeSection: some View {
    let calculationResult = calculateTotalIncome()
    let expensesMonthly = DataManager.shared.loadSimpleExpenses().reduce(0.0) { $0 + $1.amount }
    let totalWeeklyHours = incomeSources.filter { selectedSourceIDs.contains($0.id) && $0.type == .hourly }
        .reduce(0.0) { $0 + $1.hoursPerWeek }
    let hoursPerYear = max(1.0, (totalWeeklyHours > 0 ? totalWeeklyHours : 40) * 52)
    let hourlyExpenses = (expensesMonthly * 12) / hoursPerYear
    let hourlyDiff = calculationResult.hourly.net - hourlyExpenses

    return VStack(alignment: .leading, spacing: 12) {
        Label("Hourly Summary", systemImage: "clock")
            .font(.headline)
            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
        
        IncomeDetailRow(title: "Gross Income", value: calculationResult.hourly.gross, precision: 2, isDark: isDarkMode)
        IncomeDetailRow(title: "Net Income", value: calculationResult.hourly.net, precision: 2, isDark: isDarkMode)
        IncomeDetailRow(title: "Difference", value: hourlyDiff, valueColor: hourlyDiff >= 0 ? nil : AppTheme.danger, precision: 2, isDark: isDarkMode)
    }
    .timePeriodCard(isDark: isDarkMode)
    .transition(.opacity.combined(with: .move(edge: .bottom)))
}

func deleteIncomeSource(at offsets: IndexSet) {
    let sourcesToRemove = offsets.map { incomeSources[$0].id }
    selectedSourceIDs.subtract(sourcesToRemove)
    
    incomeSources.remove(atOffsets: offsets)
    if incomeSources.isEmpty {
        showResults = false
        selectedSourceIDs = []
    }
    
    // Validate remaining IDs
    validateSelectedIDs()
    
    // Save changes
    DataManager.shared.saveIncomeSources(incomeSources)
}

struct IncomeValues {
    var gross: Double
    var net: Double
}

struct IncomeResult {
    var hourly: IncomeValues
    var weekly: IncomeValues  // Add weekly values
    var monthly: IncomeValues
    var yearly: IncomeValues
}

func calculateTotalIncome() -> IncomeResult {
    var totalYearlyGross = 0.0
    var totalWeeklyHours = 0.0
    var totalYearlyNet = 0.0
    
    let filteredSources = incomeSources.filter { selectedSourceIDs.contains($0.id) }
    
    for source in filteredSources {
        let taxMultiplier = (100 - source.taxRate) / 100
        var sourceYearlyGross = 0.0
        
        switch source.type {
        case .hourly:
            sourceYearlyGross = source.amount * source.hoursPerWeek * 52
            totalWeeklyHours += source.hoursPerWeek
        case .weekly:
            sourceYearlyGross = source.amount * 52  // Convert weekly to yearly
        case .monthly:
            sourceYearlyGross = source.amount * 12
        case .yearly:
            sourceYearlyGross = source.amount
        }
        
        totalYearlyGross += sourceYearlyGross
        totalYearlyNet += sourceYearlyGross * taxMultiplier
    }
    
    let totalWeeklyGross = totalYearlyGross / 52
    let totalWeeklyNet = totalYearlyNet / 52
    
    let totalMonthlyGross = totalYearlyGross / 12
    let totalMonthlyNet = totalYearlyNet / 12
    
    // Calculate hourly values based on actual working hours
    let workingHoursPerYear = totalWeeklyHours > 0 ? totalWeeklyHours * 52 : 40 * 52 // Default to 40hrs/week if no hourly sources
    let totalHourlyGross = totalYearlyGross / workingHoursPerYear
    let totalHourlyNet = totalYearlyNet / workingHoursPerYear
    
    return IncomeResult(
        hourly: IncomeValues(gross: totalHourlyGross, net: totalHourlyNet),
        weekly: IncomeValues(gross: totalWeeklyGross, net: totalWeeklyNet),
        monthly: IncomeValues(gross: totalMonthlyGross, net: totalMonthlyNet),
        yearly: IncomeValues(gross: totalYearlyGross, net: totalYearlyNet)
    )
}

private func loadSavedData() {
    incomeSources = DataManager.shared.loadIncomeSources()
    if incomeSources.isEmpty {
        // If there are no saved income sources, don't show results
        showResults = false
    } else {
        // Restore selected IDs or select all if none were selected
        // Clean up any invalid IDs that might be in the set
        selectedSourceIDs = Set(selectedSourceIDs.filter { id in
            incomeSources.contains { $0.id == id }
        })
        
        // If no valid sources are selected, select all
        if selectedSourceIDs.isEmpty {
            selectedSourceIDs = Set(incomeSources.map { $0.id })
        }
        
        // Don't automatically show results - let user press the button
        showResults = false
    }
}

// Add this function to validate selected IDs
private func validateSelectedIDs() {
    // Only keep IDs that actually exist in income sources
    let validIDs = incomeSources.map { $0.id }
    selectedSourceIDs = selectedSourceIDs.filter { validIDs.contains($0) }
    
    // Make sure we have at least one selected if possible
    if selectedSourceIDs.isEmpty && !incomeSources.isEmpty {
        selectedSourceIDs = Set(incomeSources.map { $0.id })
    }
}
}

// Helper view for income detail rows
struct IncomeDetailRow: View {
    var title: String
    var value: Double
    var valueColor: Color? = nil
    var precision: Int = 2
    var isDark: Bool = false
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(AppTheme.textPrimary(isDark: isDark))
            
            Spacer()
            
            Text("$\(String(format: "%.\(precision)f", value))")
                .font(.subheadline.bold())
                .foregroundColor(valueColor ?? AppTheme.textPrimary(isDark: isDark))
        }
        .padding(.vertical, 4)
    }
}

// Add Color hex initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

extension ContentView.TimePeriod: Identifiable {
    var id: String { self.rawValue }
}

struct AddIncomeView: View {
    @Binding var isPresented: Bool
    @Binding var incomeSources: [IncomeSource]
    var defaultTaxRate: String
    
    @State private var name: String = ""
    @State private var amount: String = ""
    @State private var type: IncomeType = .hourly
    @State private var hoursPerWeek: String = "40"
    @State private var taxRate: String = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Income Details")) {
                    TextField("Income Name", text: $name)
                        .focused($isTextFieldFocused)
                    
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                        .focused($isTextFieldFocused)
                    
                    Picker("Income Type", selection: $type) {
                        ForEach(IncomeType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    if type == .hourly {
                        TextField("Hours per Week", text: $hoursPerWeek)
                            .keyboardType(.decimalPad)
                            .focused($isTextFieldFocused)
                    }
                    
                    TextField("Tax Rate (%)", text: $taxRate)
                        .keyboardType(.decimalPad)
                        .focused($isTextFieldFocused)
                        .placeholder(when: taxRate.isEmpty) {
                            Text("Default: \(defaultTaxRate)%")
                                .foregroundColor(.gray)
                        }
                }
            }
            .navigationTitle("Add Income Source")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    if let amountValue = Double(amount), !name.isEmpty {
                        let hoursValue = Double(hoursPerWeek) ?? 40
                        let taxRateValue = Double(taxRate) ?? Double(defaultTaxRate) ?? 9.37
                        
                        let newSource = IncomeSource(
                            name: name,
                            amount: amountValue,
                            type: type,
                            hoursPerWeek: hoursValue,
                            taxRate: taxRateValue
                        )
                        incomeSources.append(newSource)
                        
                        // Save changes
                        DataManager.shared.saveIncomeSources(incomeSources)
                        
                        isPresented = false
                    }
                }
                .disabled(name.isEmpty || amount.isEmpty)
            )
            .onAppear {
                isTextFieldFocused = true
                taxRate = defaultTaxRate
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isTextFieldFocused = false
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
        }
    }
}

struct EditIncomeView: View {
    @Binding var isPresented: Bool
    @Binding var incomeSources: [IncomeSource]
    let sourceToEdit: IncomeSource
    
    @State private var name: String
    @State private var amount: String
    @State private var type: IncomeType
    @State private var hoursPerWeek: String
    @State private var taxRate: String
    @State private var showDeleteConfirmation = false
    @FocusState private var isTextFieldFocused: Bool
    
    init(isPresented: Binding<Bool>, incomeSources: Binding<[IncomeSource]>, sourceToEdit: IncomeSource) {
        self._isPresented = isPresented
        self._incomeSources = incomeSources
        self.sourceToEdit = sourceToEdit
        
        self._name = State(initialValue: sourceToEdit.name)
        self._amount = State(initialValue: String(format: "%.2f", sourceToEdit.amount))
        self._type = State(initialValue: sourceToEdit.type)
        self._hoursPerWeek = State(initialValue: String(format: "%.0f", sourceToEdit.hoursPerWeek))
        self._taxRate = State(initialValue: String(format: "%.2f", sourceToEdit.taxRate))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Income Details")) {
                    TextField("Income Name", text: $name)
                        .focused($isTextFieldFocused)
                    
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                        .focused($isTextFieldFocused)
                    
                    Picker("Income Type", selection: $type) {
                        ForEach(IncomeType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    
                    if type == .hourly {
                        TextField("Hours per Week", text: $hoursPerWeek)
                            .keyboardType(.decimalPad)
                            .focused($isTextFieldFocused)
                    }
                    
                    TextField("Tax Rate (%)", text: $taxRate)
                        .keyboardType(.decimalPad)
                        .focused($isTextFieldFocused)
                }
                
                Section {
                    Button(action: {
                        showDeleteConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Text("Delete Income Source")
                                .foregroundColor(AppTheme.danger)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Edit Income Source")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    if let amountValue = Double(amount), !name.isEmpty {
                        let hoursValue = Double(hoursPerWeek) ?? 40
                        let taxRateValue = Double(taxRate) ?? 9.37
                        
                        if let index = incomeSources.firstIndex(where: { $0.id == sourceToEdit.id }) {
                            incomeSources[index].name = name
                            incomeSources[index].amount = amountValue
                            incomeSources[index].type = type
                            incomeSources[index].hoursPerWeek = hoursValue
                            incomeSources[index].taxRate = taxRateValue
                        }
                        
                        // Save changes
                        DataManager.shared.saveIncomeSources(incomeSources)
                        
                        isPresented = false
                    }
                }
                .disabled(name.isEmpty || amount.isEmpty)
            )
            .alert("Delete Income Source", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    if let index = incomeSources.firstIndex(where: { $0.id == sourceToEdit.id }) {
                        incomeSources.remove(at: index)
                        
                        // Save changes
                        DataManager.shared.saveIncomeSources(incomeSources)
                        
                        isPresented = false
                    }
                }
            } message: {
                Text("Are you sure you want to delete this income source? This action cannot be undone.")
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        isTextFieldFocused = false
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

struct IncomeSourceRow: View {
    let source: IncomeSource
    let isDarkMode: Bool
    let onTap: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(source.name)
                    .font(.headline)
                    .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                Text("\(source.type.rawValue): $\(String(format: "%.2f", source.amount))")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                Text("Tax Rate: \(String(format: "%.1f", source.taxRate))%")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
            }
            Spacer()
            if source.type == .hourly {
                HStack {
                    Image(systemName: "clock")
                    Text("\(Int(source.hoursPerWeek)) hrs/wk")
                }
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                .padding(6)
                .background(AppTheme.secondaryColor(isDark: isDarkMode).opacity(0.1))
                .cornerRadius(8)
            }
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode).opacity(0.5))
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
        .background(Color.clear) // Ensures the background is tappable
    }
}



