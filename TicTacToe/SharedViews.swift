import SwiftUI

// MARK: - Widok Planszy (Współdzielony)
struct BoardView: View {
    let board: [Player?]
    let onTap: (Int) -> Void

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 15) {
            ForEach(0..<9, id: \.self) { index in
                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.blue.opacity(0.1))
                        .aspectRatio(1, contentMode: .fit)
                    if let player = board[index] {
                        Text(player.rawValue)
                            .font(.system(size: 60, weight: .bold))
                            .foregroundColor(player == .x ? .blue : .red)
                    }
                }
                .onTapGesture { onTap(index) }
            }
        }
        .padding()
    }
}

// MARK: - Wskaźnik Timera (Współdzielony)
struct TimerView: View {
    let timeRemaining: Int

    var body: some View {
        Text("Czas na ruch: \(timeRemaining)s")
            .font(.title2)
            .foregroundColor(timeRemaining <= 5 ? .red : .primary)
    }
}

// MARK: - Przyciski po zakończeniu gry (Współdzielone)
struct GameOverButtonsView: View {
    let rematchLabel: String
    let rematchColor: Color
    let rematchDisabled: Bool
    let onRematch: () -> Void
    let onQuit: () -> Void

    var body: some View {
        HStack(spacing: 15) {
            actionButton(title: rematchLabel, color: rematchColor, action: onRematch)
                .disabled(rematchDisabled)
            actionButton(title: "Powrót\ndo menu", color: .red, action: onQuit)
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func actionButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .bold()
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 70)
                .padding(.horizontal, 5)
                .background(color)
                .foregroundColor(.white)
                .cornerRadius(10)
        }
    }
}
