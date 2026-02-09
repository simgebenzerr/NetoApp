import SwiftUI
import SwiftData

// MARK: - Data Model
@Model
class Expense {
    var title: String
    var amount: Double
    var typeString: String
    
    init(title: String, amount: Double, type: ExpenseType) {
        self.title = title
        self.amount = amount
        self.typeString = type.rawValue
    }
    
    var type: ExpenseType {
        ExpenseType(rawValue: typeString) ?? .zorunlu
    }
}

enum ExpenseType: String, CaseIterable, Identifiable {
    case zorunlu = "Zorunlu", ihtiyac = "İhtiyaç", keyfi = "Keyfi"
    var id: String { self.rawValue }
    var color: Color {
        switch self {
        case .zorunlu: return .red
        case .ihtiyac: return .orange
        case .keyfi: return .green
        }
    }
}

// MARK: - Main UI View
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.amount, order: .reverse) private var harcamalar: [Expense]
    
    // Persistent User Settings
    @AppStorage("kullanici_maas") private var maas: Double = 50000
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    // UI State Management
    @State private var showingAddExpense = false
    @State private var showingEditMaas = false
    @State private var newTitle = ""
    @State private var newAmount = ""
    @State private var selectedType: ExpenseType = .zorunlu
    @State private var tempMaas = ""
    
    // Calculated Properties
    var toplamGider: Double { harcamalar.reduce(0) { $0 + $1.amount } }
    
    func totalForType(_ type: ExpenseType) -> Double {
        harcamalar.filter { $0.type == type }.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background Layer
                (isDarkMode ? Color.black : Color(white: 0.96)).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    
                    // --- Header Card Section ---
                    Button(action: {
                        tempMaas = String(format: "%.0f", maas)
                        showingEditMaas = true
                    }) {
                        VStack(alignment: .leading, spacing: 18) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text("Toplam Maaş").font(.caption).foregroundColor(.white.opacity(0.7))
                                    Image(systemName: "pencil").font(.system(size: 10)).foregroundColor(.white.opacity(0.5))
                                }
                                Text("₺\(String(format: "%.0f", maas))")
                                    .font(.system(size: 38, weight: .bold, design: .rounded))
                                    .foregroundColor(.white)
                            }
                            
                            // Visual Distribution Bar
                            if toplamGider > 0 {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Harcama Dağılımı").font(.system(size: 10, weight: .bold)).foregroundColor(.white.opacity(0.5))
                                    GeometryReader { geo in
                                        HStack(spacing: 2) {
                                            Rectangle().fill(Color.red)
                                                .frame(width: geo.size.width * CGFloat(totalForType(.zorunlu) / toplamGider))
                                            Rectangle().fill(Color.orange)
                                                .frame(width: geo.size.width * CGFloat(totalForType(.ihtiyac) / toplamGider))
                                            Rectangle().fill(Color.green)
                                                .frame(width: geo.size.width * CGFloat(totalForType(.keyfi) / toplamGider))
                                        }
                                    }
                                    .frame(height: 8)
                                    .cornerRadius(4)
                                    .clipped()
                                }
                            }
                            
                            Divider().background(Color.white.opacity(0.2))
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Kalan Tutar").font(.caption2).foregroundColor(.white.opacity(0.5))
                                    Text("₺\(String(format: "%.2f", maas - toplamGider))")
                                        .font(.callout).bold().foregroundColor(.green)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Toplam Gider").font(.caption2).foregroundColor(.white.opacity(0.5))
                                    Text("₺\(Int(toplamGider))")
                                        .font(.callout).bold().foregroundColor(.red)
                                }
                            }
                        }
                        .padding(25)
                        .background(RoundedRectangle(cornerRadius: 30).fill(Color(red: 0.08, green: 0.09, blue: 0.12)))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding()
                    
                    // --- List Header ---
                    HStack {
                        Text("HARCAMALAR")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.gray)
                        Spacer()
                        Button(action: { showingAddExpense = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(.horizontal, 25)
                    .padding(.bottom, 10)
                    
                    // --- Expense List Section ---
                    if harcamalar.isEmpty {
                        ContentUnavailableView("Harcama Yok", systemImage: "chart.pie", description: Text("Giderlerini ekleyerek dağılımı gör."))
                            .padding(.top, 50)
                    } else {
                        List {
                            ForEach(harcamalar) { item in
                                HStack(spacing: 15) {
                                    Circle().fill(item.type.color).frame(width: 8, height: 8)
                                    VStack(alignment: .leading) {
                                        Text(item.title).fontWeight(.semibold)
                                        Text(item.type.rawValue).font(.caption2).foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Text("-₺\(Int(item.amount))")
                                        .font(.system(.body, design: .monospaced))
                                        .bold()
                                }
                                .listRowBackground(Color.clear)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        modelContext.delete(item)
                                    } label: {
                                        Label("Sil", systemImage: "trash.fill")
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                    }
                    Spacer()
                }
            }
            .navigationTitle("NETO")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(isDarkMode ? .dark : .light)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { isDarkMode.toggle() } label: {
                        Image(systemName: isDarkMode ? "sun.max.fill" : "moon.fill")
                            .foregroundColor(isDarkMode ? .yellow : .primary)
                    }
                }
            }
            // --- Modals & Sheets ---
            .sheet(isPresented: $showingEditMaas) {
                NavigationStack {
                    Form {
                        Section("MAAŞ") { TextField("Yeni Maaş", text: $tempMaas).keyboardType(.decimalPad) }
                    }
                    .navigationTitle("Maaş Düzenle")
                    .toolbar { Button("Kaydet") { if let v = Double(tempMaas) { maas = v; showingEditMaas = false } } }
                }
                .presentationDetents([.fraction(0.3)])
            }
            .sheet(isPresented: $showingAddExpense) {
                NavigationStack {
                    Form {
                        Section("DETAY") {
                            TextField("Gider Adı", text: $newTitle)
                            TextField("Tutar", text: $newAmount).keyboardType(.decimalPad)
                        }
                        Section("TÜR") {
                            Picker("Tür", selection: $selectedType) {
                                ForEach(ExpenseType.allCases) { type in Text(type.rawValue).tag(type) }
                            }.pickerStyle(.segmented)
                        }
                    }
                    .navigationTitle("Yeni Gider")
                    .toolbar { Button("Ekle") { addExpense() }.disabled(newTitle.isEmpty || newAmount.isEmpty) }
                }
                .presentationDetents([.medium])
            }
        }
    }
    
    // MARK: - Helper Methods
    func addExpense() {
        if let amount = Double(newAmount) {
            let expense = Expense(title: newTitle, amount: amount, type: selectedType)
            modelContext.insert(expense)
            newTitle = ""; newAmount = ""; showingAddExpense = false
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}
