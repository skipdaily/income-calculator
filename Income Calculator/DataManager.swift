import Foundation

class DataManager {
    static let shared = DataManager()
    private let incomesKey = "savedIncomeSources"
    private let expensesKey = "savedExpenses"
    
    // Get the document directory URL
    private var documentDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    // File URLs
    private var incomesURL: URL {
        documentDirectory.appendingPathComponent("\(incomesKey).json")
    }
    
    private var expensesURL: URL {
        documentDirectory.appendingPathComponent("\(expensesKey).json")
    }
    
    // MARK: - Generic helpers
    private func url(for key: String) -> URL { documentDirectory.appendingPathComponent("\(key).json") }

    func saveArray<T: Codable>(_ array: [T], key: String) {
        let url = url(for: key)
        do {
            let data = try JSONEncoder().encode(array)
            try data.write(to: url)
            print("Saved array[\(T.self)] count=\(array.count) to \(url.path)")
        } catch {
            print("Failed to save array[\(T.self)]: \(error)")
        }
    }

    func loadArray<T: Codable>(key: String, as type: [T].Type) -> [T] {
        let url = url(for: key)
        do {
            let data = try Data(contentsOf: url)
            let value = try JSONDecoder().decode(type, from: data)
            print("Loaded array[\(T.self)] count=\(value.count) from \(url.path)")
            return value
        } catch {
            print("Failed to load array[\(T.self)]: \(error)")
            return []
        }
    }

    // MARK: - Income Sources
    func saveIncomeSources(_ incomeSources: [IncomeSource]) {
        saveArray(incomeSources, key: incomesKey)
    }

    func loadIncomeSources() -> [IncomeSource] {
        loadArray(key: incomesKey, as: [IncomeSource].self)
    }

    // MARK: - Simple Expenses (new Expenses view)
    func saveSimpleExpenses(_ expenses: [SimpleExpense]) {
        saveArray(expenses, key: expensesKey)
    }

    func loadSimpleExpenses() -> [SimpleExpense] {
        loadArray(key: expensesKey, as: [SimpleExpense].self)
    }
}
