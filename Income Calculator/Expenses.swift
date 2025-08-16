//
//  Expenses.swift
//  Income Calculator
//
//  Created by Thomas Gould on 8/7/25.
//

import SwiftUI
import Foundation

// Enhanced expense structure with editing capabilities
struct SimpleExpense: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var dueDate: Int
    var category: String
    
    init(name: String, amount: Double, dueDate: Int = 1, category: String) {
        self.name = name
        self.amount = amount
        self.dueDate = dueDate
        self.category = category
    }
}

// ObservableObject class that manages all expense data and operations
class SimpleExpenseTracker: ObservableObject {
    @Published var expenses: [SimpleExpense] = []
    
    var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
    
    init() {
        let saved = DataManager.shared.loadSimpleExpenses()
        if saved.isEmpty {
            loadDefaultExpenses()
        } else {
            expenses = saved
        }
    }
    
    private func loadDefaultExpenses() {
        expenses = [
            SimpleExpense(name: "Rent", amount: 1200.00, dueDate: 1, category: "Housing"),
        
            SimpleExpense(name: "Dining Out", amount: 180.00, dueDate: 30, category: "Food")
        ]
    }
    
    func updateExpense(id: UUID, amount: Double) {
        if let index = expenses.firstIndex(where: { $0.id == id }) {
            expenses[index].amount = amount
            DataManager.shared.saveSimpleExpenses(expenses)
        }
    }
    
    func clearExpenseAmount(id: UUID) {
        if let index = expenses.firstIndex(where: { $0.id == id }) {
            expenses[index].amount = 0.0
            DataManager.shared.saveSimpleExpenses(expenses)
        }
    }
    
    func deleteExpense(id: UUID) {
        expenses.removeAll { $0.id == id }
        DataManager.shared.saveSimpleExpenses(expenses)
    }
    
    func addExpense(name: String, amount: Double, dueDate: Int = 1, category: String = "Other") {
        let newExpense = SimpleExpense(name: name, amount: amount, dueDate: dueDate, category: category)
        expenses.append(newExpense)
        DataManager.shared.saveSimpleExpenses(expenses)
    }
    
    func removeExpense(at indexSet: IndexSet) {
        expenses.remove(atOffsets: indexSet)
        DataManager.shared.saveSimpleExpenses(expenses)
    }

    func updateExpenseDetails(id: UUID, name: String, amount: Double, dueDate: Int, category: String) {
        if let index = expenses.firstIndex(where: { $0.id == id }) {
            expenses[index].name = name
            expenses[index].amount = amount
            expenses[index].dueDate = dueDate
            expenses[index].category = category
            DataManager.shared.saveSimpleExpenses(expenses)
        }
    }
}

struct ExpensesView: View {
    @ObservedObject var expenseTracker: SimpleExpenseTracker
    @Binding var isDarkMode: Bool
    @State private var showingAddExpense = false
    @State private var newExpenseName = ""
    @State private var newExpenseAmount = ""
    @FocusState private var isTextFieldFocused: Bool
    @State private var editingExpense: SimpleExpense? = nil
    
    var filteredExpenses: [SimpleExpense] {
        return expenseTracker.expenses.sorted { lhs, rhs in
            if lhs.dueDate != rhs.dueDate { return lhs.dueDate < rhs.dueDate }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }
    
    var body: some View {
        ZStack {
            AppTheme.backgroundColor(isDark: isDarkMode).ignoresSafeArea()
            
            VStack(spacing: 8) {
                // Header card showing total expenses with add button
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Total Expenses")
                            .font(.headline)
                            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                        
                        Text("$\(String(format: "%.2f", expenseTracker.totalExpenses))")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(AppTheme.danger)
                    }
                    
                    Spacer()
                    
                    // Circular add button with gradient background
                    Button(action: {
                        showingAddExpense = true
                    }) {
                        Image(systemName: "plus")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(12)
                            .background(AppTheme.primaryGradient(isDark: isDarkMode))
                            .clipShape(Circle())
                    }
                }
                .padding()
                .background(AppTheme.cardBackground(isDark: isDarkMode))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(isDarkMode ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
                .padding(.horizontal)
                
                // Date section showing current date
                HStack(alignment: .center) {
                    // Current date (left)
                    Text(getCurrentDateAndTime())
                        .font(.caption)
                        .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                    Spacer()
                    // Remaining tracker (right)
                    HStack(spacing: 6) {
                        Text("Remaining")
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                        Text("$\(String(format: "%.2f", calculateRemainingForMonth()))")
                            .font(.caption)
                            .foregroundColor(AppTheme.textPrimary(isDark: isDarkMode))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(AppTheme.cardBackground(isDark: isDarkMode))
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(isDarkMode ? 0.3 : 0.05), radius: 10, x: 0, y: 4)
                .padding(.horizontal)
                
                // Main content area - either empty state or expense list
                if filteredExpenses.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "dollarsign.square.fill")
                            .font(.system(size: 40))
                            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode).opacity(0.3))
                            
                        Text("No expenses added yet")
                            .font(.subheadline)
                            .foregroundColor(AppTheme.textSecondary(isDark: isDarkMode))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    List(filteredExpenses) { expense in
                        SimpleExpenseRow(
                            expense: expense,
                            isDark: isDarkMode,
                            onAmountChanged: { newAmount in
                                expenseTracker.updateExpense(id: expense.id, amount: newAmount)
                            }
                        )
                        .listRowBackground(AppTheme.cardBackground(isDark: isDarkMode))
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(action: {
                                editingExpense = expense
                            }) {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(.blue)
                            
                            Button(action: {
                                expenseTracker.deleteExpense(id: expense.id)
                            }) {
                                Label("Delete", systemImage: "trash")
                            }
                            .tint(.red)
                        }
                    }
                    .listStyle(.plain)
                    .background(AppTheme.backgroundColor(isDark: isDarkMode))
                    .scrollContentBackground(.hidden)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .padding(.horizontal)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .navigationTitle("Expenses")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            configureExpensesNavigationBar()
        }
        .onChange(of: isDarkMode) { _, _ in
            configureExpensesNavigationBar()
        }
    // Ensure nav bar reflects the chosen theme immediately
    .toolbarBackground(AppTheme.cardBackground(isDark: isDarkMode), for: .navigationBar)
    .toolbarBackground(.visible, for: .navigationBar)
    .toolbarColorScheme(isDarkMode ? .dark : .light, for: .navigationBar)
        .toolbar {
            // Done button for keyboard toolbar
            ToolbarItem(placement: .keyboard) {
                Button("Done") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            // Add Expense modal
            SimpleAddExpenseView(
                isPresented: $showingAddExpense,
                expenseName: $newExpenseName,
                expenseAmount: $newExpenseAmount,
                isDark: isDarkMode,
                onSave: { dueDate, category in
                    if let amount = Double(newExpenseAmount), !newExpenseName.isEmpty {
                        expenseTracker.addExpense(name: newExpenseName, amount: amount, dueDate: dueDate, category: category)
                        newExpenseName = ""
                        newExpenseAmount = ""
                    }
                }
            )
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
        .sheet(item: $editingExpense) { exp in
            SimpleEditExpenseView(
                isPresented: Binding(
                    get: { editingExpense != nil },
                    set: { if !$0 { editingExpense = nil } }
                ),
                expense: exp,
                isDark: isDarkMode,
                onSave: { name, amount, dueDate, category in
                    expenseTracker.updateExpenseDetails(id: exp.id, name: name, amount: amount, dueDate: dueDate, category: category)
                }
            )
            .preferredColorScheme(isDarkMode ? .dark : .light)
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
    private func getCurrentDateAndTime() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE MMM d"
        formatter.timeZone = TimeZone(identifier: "America/Los_Angeles")
        return formatter.string(from: Date())
    }
    
    private func getCurrentDayOfMonth() -> Int {
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(identifier: "America/Los_Angeles") ?? calendar.timeZone
        let day = calendar.component(.day, from: Date())
        return day
    }
    
    // Remaining = sum of expenses whose dueDate is after today (rest of month)
    private func calculateRemainingForMonth() -> Double {
        let today = getCurrentDayOfMonth()
        return expenseTracker.expenses
            .filter { $0.dueDate > today }
            .reduce(0.0) { $0 + max(0, $1.amount) }
    }
    
    private func configureExpensesNavigationBar() {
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

        // Force immediate update so changes apply without navigating away
        DispatchQueue.main.async {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                for window in windowScene.windows {
                    window.rootViewController?.setNeedsStatusBarAppearanceUpdate()
                    window.rootViewController?.view.setNeedsLayout()
                    window.rootViewController?.view.layoutIfNeeded()
                }
            }
        }
    }
}

struct SimpleExpenseRow: View {
    let expense: SimpleExpense
    let isDark: Bool
    let onAmountChanged: (Double) -> Void
    
    @State private var amountString: String
    @FocusState private var isAmountFocused: Bool
    
    init(expense: SimpleExpense, isDark: Bool, onAmountChanged: @escaping (Double) -> Void) {
        self.expense = expense
        self.isDark = isDark
        self.onAmountChanged = onAmountChanged
        self._amountString = State(initialValue: expense.amount > 0 ? String(format: "%.2f", expense.amount) : "")
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Category icon with colored background
            Image(systemName: getCategoryIcon(for: expense.category))
                .font(.system(size: 16))
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(getCategoryColor(for: expense.category))
                .cornerRadius(8)
            
            // Expense name and due date
            VStack(alignment: .leading, spacing: 2) {
                Text(expense.name)
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                
                Text("Due: \(expense.dueDate)\(getDaySuffix(for: expense.dueDate))")
                    .font(.caption)
                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
            }
            
            Spacer()
            
            // Amount input field styled as a button
            Button(action: {
                isAmountFocused = true
            }) {
                HStack(spacing: 4) {
                    Text("$")
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                    
                    TextField("", text: $amountString)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                        .focused($isAmountFocused)
                        .font(.subheadline.bold())
                        .foregroundColor(AppTheme.danger)
                        .onChange(of: amountString) { _, newValue in
                            if let amount = Double(newValue) {
                                onAmountChanged(amount)
                            } else if newValue.isEmpty {
                                onAmountChanged(0)
                            }
                        }
                        .onChange(of: expense.amount) { _, newAmount in
                            amountString = newAmount > 0 ? String(format: "%.2f", newAmount) : ""
                        }
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 12)
                .background(AppTheme.danger.opacity(0.1))
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
        }
    }
    
    func getDaySuffix(for day: Int) -> String {
        switch day {
        case 1, 21, 31: return "st"
        case 2, 22: return "nd"
        case 3, 23: return "rd"
        default: return "th"
        }
    }
    
    func getCategoryIcon(for category: String) -> String {
        switch category.lowercased() {
        case "housing":
            return "house.fill"
        case "utilities":
            return "bolt.fill"
        case "food":
            return "cart.fill"
        case "transportation":
            return "car.fill"
        case "insurance":
            return "checkmark.shield.fill"
        case "entertainment & leisure":
            return "sparkles.tv"
        case "healthcare":
            return "stethoscope"
        case "debt payments":
            return "creditcard.fill"
        case "savings & investments":
            return "banknote"
        case "subscriptions":
            return "play.tv"
        case "personal & household items":
            return "bag.fill"
        case "miscellaneous":
            return "ellipsis.circle.fill"
        case "education & learning":
            return "graduationcap.fill"
        case "gifts & donations":
            return "gift.fill"
        case "maintenance & repairs":
            return "wrench.fill"
        default:
            return "creditcard.fill"
        }
    }
    
    func getCategoryColor(for category: String) -> Color {
        switch category.lowercased() {
        case "housing":
            return Color(hex: "8b5cf6") // Purple
        case "utilities":
            return Color(hex: "3b82f6") // Blue
        case "food":
            return Color(hex: "f59e0b") // Amber
        case "transportation":
            return Color(hex: "22c55e") // Green
        case "insurance":
            return Color(hex: "f43f5e") // Pink
        case "entertainment & leisure":
            return Color(hex: "14b8a6") // Teal
        case "healthcare":
            return Color(hex: "ef4444") // Red
        case "debt payments":
            return Color(hex: "f97316") // Orange
        case "savings & investments":
            return Color(hex: "16a34a") // Dark Green
        case "subscriptions":
            return Color(hex: "06b6d4") // Cyan
        case "personal & household items":
            return Color(hex: "a855f7") // Violet
        case "miscellaneous":
            return Color(hex: "64748b") // Slate
        case "education & learning":
            return Color(hex: "0ea5e9") // Sky Blue
        case "gifts & donations":
            return Color(hex: "eab308") // Yellow
        case "maintenance & repairs":
            return Color(hex: "9333ea") // Purple
        default:
            return Color(hex: "64748b") // Slate
        }
    }
}

// Modal view for adding new expenses
struct SimpleAddExpenseView: View {
    @Binding var isPresented: Bool
    @Binding var expenseName: String
    @Binding var expenseAmount: String
    let isDark: Bool
    var onSave: (Int, String) -> Void
    
    @State private var dueDateString: String = "1"
    @State private var selectedCategory: String = "Other"
    @FocusState private var isTextFieldFocused: Bool
    
    private let categories = [
        "Other",
        "Housing",
        "Utilities",
        "Food",
        "Transportation",
        "Insurance",
        "Healthcare",
        "Debt Payments",
        "Savings & Investments",
        "Subscriptions",
        "Personal & Household Items",
        "Entertainment & Leisure",
        "Miscellaneous",
        "Education & Learning",
        "Gifts & Donations",
        "Maintenance & Repairs"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundColor(isDark: isDark).ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Header icon
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(AppTheme.secondaryColor(isDark: isDark))
                        .padding()
                    
                    VStack(spacing: 16) {
                        // Expense name input field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Expense Name")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            
                            HStack {
                                Image(systemName: "tag.fill")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                
                                TextField("e.g. Rent, Utilities", text: $expenseName)
                                    .focused($isTextFieldFocused)
                                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                        
                        // Amount input field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Amount")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            
                            HStack {
                                Image(systemName: "dollarsign")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                
                                TextField("0.00", text: $expenseAmount)
                                    .keyboardType(.decimalPad)
                                    .focused($isTextFieldFocused)
                                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                        
                        // Category picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            
                            HStack {
                                Image(systemName: "folder.fill")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                
                                Picker("Category", selection: $selectedCategory) {
                                    ForEach(categories, id: \.self) { category in
                                        Text(category).tag(category)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                        
                        // Due date input field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Due Date")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                
                                TextField("Day of month (1-31)", text: $dueDateString)
                                    .keyboardType(.numberPad)
                                    .focused($isTextFieldFocused)
                                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    // Save button
                    Button(action: {
                        let dueDate = max(1, min(31, Int(dueDateString) ?? 1))
                        onSave(dueDate, selectedCategory)
                        isPresented = false
                    }) {
                        Text("Save Expense")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                expenseName.isEmpty || expenseAmount.isEmpty ?
                                    LinearGradient(
                                        colors: [Color.gray.opacity(0.3), Color.gray.opacity(0.3)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ) : AppTheme.primaryGradient(isDark: isDark)
                            )
                            .cornerRadius(16)
                            .shadow(
                                color: expenseName.isEmpty || expenseAmount.isEmpty ?
                                    Color.clear : AppTheme.secondaryColor(isDark: isDark).opacity(0.3),
                                radius: 5, x: 0, y: 3
                            )
                    }
                    .disabled(expenseName.isEmpty || expenseAmount.isEmpty)
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                }
            )
            .toolbar {
                ToolbarItem(placement: .keyboard) {
                    Button("Done") {
                        isTextFieldFocused = false
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }
}

// Modal view for editing an existing expense
struct SimpleEditExpenseView: View {
    @Binding var isPresented: Bool
    let expense: SimpleExpense
    let isDark: Bool
    var onSave: (String, Double, Int, String) -> Void
    
    @State private var name: String = ""
    @State private var amount: String = ""
    @State private var dueDateString: String = "1"
    @State private var selectedCategory: String = "Other"
    @FocusState private var isTextFieldFocused: Bool
    
    private let categories = [
        "Other",
        "Housing",
        "Utilities",
        "Food",
        "Transportation",
        "Insurance",
        "Healthcare",
        "Debt Payments",
        "Savings & Investments",
        "Subscriptions",
        "Personal & Household Items",
        "Entertainment & Leisure",
        "Miscellaneous",
        "Education & Learning",
        "Gifts & Donations",
        "Maintenance & Repairs"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.backgroundColor(isDark: isDark).ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(AppTheme.secondaryColor(isDark: isDark))
                        .padding()
                    
                    VStack(spacing: 16) {
                        // Name
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Expense Name")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            HStack {
                                Image(systemName: "tag.fill")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                TextField("Name", text: $name)
                                    .focused($isTextFieldFocused)
                                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                        
                        // Amount
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Amount")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            HStack {
                                Image(systemName: "dollarsign")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                TextField("0.00", text: $amount)
                                    .keyboardType(.decimalPad)
                                    .focused($isTextFieldFocused)
                                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                        
                        // Category
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            HStack {
                                Image(systemName: "folder.fill")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                Picker("Category", selection: $selectedCategory) {
                                    ForEach(categories, id: \.self) { category in
                                        Text(category).tag(category)
                                    }
                                }
                                .pickerStyle(MenuPickerStyle())
                                .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                        
                        // Due date
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Due Date")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                            HStack {
                                Image(systemName: "calendar")
                                    .foregroundColor(AppTheme.textSecondary(isDark: isDark))
                                TextField("Day of month (1-31)", text: $dueDateString)
                                    .keyboardType(.numberPad)
                                    .focused($isTextFieldFocused)
                                    .foregroundColor(AppTheme.textPrimary(isDark: isDark))
                            }
                            .padding()
                            .background(AppTheme.cardBackground(isDark: isDark))
                            .cornerRadius(12)
                            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 5, x: 0, y: 2)
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    Button(action: {
                        let newName = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        let amountVal = Double(amount) ?? 0
                        let due = max(1, min(31, Int(dueDateString) ?? expense.dueDate))
                        onSave(newName.isEmpty ? expense.name : newName, amountVal, due, selectedCategory)
                        isPresented = false
                    }) {
                        Text("Save Changes")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.primaryGradient(isDark: isDark))
                            .cornerRadius(16)
                            .shadow(color: AppTheme.secondaryColor(isDark: isDark).opacity(0.3), radius: 5, x: 0, y: 3)
                    }
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("Edit Expense")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("Cancel") { isPresented = false }
            )
            .toolbar {
                ToolbarItem(placement: .keyboard) {
                    Button("Done") {
                        isTextFieldFocused = false
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                }
            }
            .onAppear {
                name = expense.name
                amount = String(format: "%.2f", expense.amount)
                dueDateString = String(expense.dueDate)
                selectedCategory = expense.category
                isTextFieldFocused = true
            }
        }
    }
}

struct ExpensesView_Previews: PreviewProvider {
    static var previews: some View {
        ExpensesView(expenseTracker: SimpleExpenseTracker(), isDarkMode: .constant(false))
    }
}
