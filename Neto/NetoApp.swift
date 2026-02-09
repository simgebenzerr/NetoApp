import SwiftUI
import SwiftData

@main
struct NetoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // İŞTE BU SATIR VERİLERİNİ TUTAN KASA!
        // Bu satır olmazsa veriler kaydolmaz.
        .modelContainer(for: Expense.self)
    }
}
