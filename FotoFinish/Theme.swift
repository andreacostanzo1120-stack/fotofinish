import SwiftUI

/// Colori dell'app: pista, corsie, semaforo di partenza e traguardo.
enum Theme {
    static let track = Color(red: 0.82, green: 0.29, blue: 0.16)
    static let night = Color(red: 0.08, green: 0.13, blue: 0.24)
    static let amber = Color(red: 0.86, green: 0.55, blue: 0.00)
    static let finish = Color(red: 0.07, green: 0.52, blue: 0.35)

    private static let athletes: [Color] = [.blue, .purple, .pink, .teal, .indigo, .brown, .orange, .cyan]

    /// Stesso nome, stesso colore, ovunque nell'app.
    static func color(for name: String) -> Color {
        if name.isEmpty { return .gray }
        let sum = name.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return athletes[sum % athletes.count]
    }
}

struct Avatar: View {
    let name: String
    var size: CGFloat = 28

    private var initials: String {
        let parts = name.split(separator: " ")
        if parts.count > 1 { return (String(parts[0].prefix(1)) + String(parts[1].prefix(1))).uppercased() }
        return name.isEmpty ? "?" : String(name.prefix(2)).uppercased()
    }

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.4, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(width: size, height: size)
            .background(Theme.color(for: name))
            .clipShape(Circle())
            .accessibilityHidden(true)
    }
}

/// La bandiera a scacchi del traguardo.
struct FinishStrip: View {
    var body: some View {
        Canvas { ctx, size in
            let side = size.height / 2
            for column in 0...Int(size.width / side) {
                for row in 0..<2 where (column + row) % 2 == 0 {
                    let square = CGRect(x: CGFloat(column) * side, y: CGFloat(row) * side, width: side, height: side)
                    ctx.fill(Path(square), with: .color(.white.opacity(0.85)))
                }
            }
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

struct RecoveryCard: View {
    let end: Date
    let skip: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "hourglass")
            Text("Recupero")
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                Text(fmtDuration(max(0, end.timeIntervalSinceNow)))
                    .font(.title.weight(.bold).monospacedDigit())
            }
            Spacer()
            Button("Salta", action: skip).buttonStyle(.bordered)
        }
        .padding(12)
        .background(Theme.amber.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
