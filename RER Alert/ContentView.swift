import SwiftUI
import UserNotifications

struct ContentView: View {
    @State private var selectedStrada: Strada? = CALENDARE_TEST.first
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Header
                HeaderView()
                
                // Picker
                StreetPickerView(selectedStrada: $selectedStrada)
                
                // Next collection card
                if let strada = selectedStrada,
                   let nextZi = strada.zile.first(where: { isInFuture($0.data) }) {
                    NextCollectionCard(zi: nextZi, strada: strada)
                }
                
                // Collection list
                if let strada = selectedStrada {
                    CollectionListView(zile: strada.zile)
                }
                
                Spacer()
                
                // Button
                NotificationButton(selectedStrada: selectedStrada)
            }
            .navigationTitle("RER Alert")
        }
    }
}

// MARK: - Subviews

struct HeaderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("🗑️ RER Alert Oradea")
                .font(.title2)
                .fontWeight(.bold)
            Text("Notificări pentru colectarea deșeurilor")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

struct StreetPickerView: View {
    @Binding var selectedStrada: Strada?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Selectează strada")
                .font(.headline)
            
            Picker("Strada", selection: $selectedStrada) {
                ForEach(CALENDARE_TEST, id: \.id) { strada in
                    Text("\(strada.nume)")
                        .tag(Optional(strada))
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity)
            .padding(10)
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
        .padding(.horizontal)
    }
}

struct NextCollectionCard: View {
    let zi: ZiColectare
    let strada: Strada
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Mâine se ridică:")
                    .font(.caption)
                    .foregroundColor(.gray)
                HStack {
                    Text(getIconForTip(zi.tip))
                        .font(.system(size: 24))
                    VStack(alignment: .leading) {
                        Text(getTipLabel(zi.tip))
                            .font(.headline)
                        Text(formatDate(zi.data))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
            }
            Spacer()
            Image(systemName: "bell.fill")
                .foregroundColor(.green)
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

struct CollectionListView: View {
    let zile: [ZiColectare]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Program complet")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(zile) { zi in
                        CollectionRow(zi: zi)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
}

struct CollectionRow: View {
    let zi: ZiColectare
    
    var body: some View {
        HStack(spacing: 12) {
            Text(getIconForTip(zi.tip))
                .font(.system(size: 20))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(getTipLabel(zi.tip))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text("\(formatDate(zi.data)) • \(zi.ziSaptamanii)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if isInFuture(zi.data) {
                Text("Viitor")
                    .font(.caption2)
                    .foregroundColor(.blue)
                    .padding(4)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(4)
            }
        }
        .padding(10)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}

struct NotificationButton: View {
    let selectedStrada: Strada?
    
    var body: some View {
        Button(action: scheduleNotifications) {
            HStack {
                Image(systemName: "bell")
                Text("Activează notificări")
            }
            .frame(maxWidth: .infinity)
            .padding(12)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding(.horizontal)
    }
    
    func scheduleNotifications() {
        guard let strada = selectedStrada else { return }
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            if granted {
                DispatchQueue.main.async {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
        }
        
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        for zi in strada.zile {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd"
            guard let collectionDate = formatter.date(from: zi.data) else { continue }
            
            let notifDate = collectionDate.addingTimeInterval(-24 * 3600)
            let content = UNMutableNotificationContent()
            content.title = "🗑️ RER Alert"
            content.body = "Mâine: \(getTipLabel(zi.tip))"
            content.sound = .default
            
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notifDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: zi.id, content: content, trigger: trigger)
            
            UNUserNotificationCenter.current().add(request)
        }
        
        print("✅ Notificări activate")
    }
}

// MARK: - Helpers

func isInFuture(_ dateString: String) -> Bool {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    guard let date = formatter.date(from: dateString) else { return false }
    return date > Date()
}

func formatDate(_ dateString: String) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd"
    guard let date = formatter.date(from: dateString) else { return dateString }
    
    let out = DateFormatter()
    out.dateFormat = "dd MMM"
    out.locale = Locale(identifier: "ro_RO")
    return out.string(from: date)
}

func getTipLabel(_ tip: String) -> String {
    switch tip {
    case "rezidual": return "Rezidual"
    case "plastic": return "Plastic"
    case "hartie": return "Hârtie"
    case "biodegradabil": return "Bio"
    default: return tip
    }
}

func getIconForTip(_ tip: String) -> String {
    switch tip {
    case "rezidual": return "⬛"
    case "plastic": return "🟨"
    case "hartie": return "🟦"
    case "biodegradabil": return "🟫"
    default: return "🗑️"
    }
}

#Preview {
    ContentView()
}
 
