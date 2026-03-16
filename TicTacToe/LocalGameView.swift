import SwiftUI

// MARK: - Gra Lokalna
struct LocalGameView: View {
    @ObservedObject var gameManager: GameManager

    var body: some View {
        VStack(spacing: 20) {
            Text("Gra lokalna")
                .font(.headline)
                .foregroundColor(.gray)

            TimerView(timeRemaining: gameManager.timeRemaining)

            Text("Teraz ruch: \(gameManager.currentPlayer.rawValue)")
                .font(.title)
                .foregroundColor(gameManager.currentPlayer == .x ? .blue : .red)
                .bold()

            BoardView(board: gameManager.board) { index in
                gameManager.makeLocalMove(at: index)
            }

            if gameManager.winner == nil && !gameManager.isDraw {
                quitButton
            } else {
                gameOverView
            }

            Spacer()
        }
        .padding(.top)
    }

    private var quitButton: some View {
        Button(action: { gameManager.quitLocalGame() }) {
            Text("Zakończ grę")
                .font(.headline)
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(10)
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }

    private var gameOverView: some View {
        VStack(spacing: 15) {
            if let winner = gameManager.winner {
                Text("Wygrywa: \(winner.rawValue)!")
                    .font(.largeTitle).foregroundColor(.green).bold()
            } else {
                Text("Remis!").font(.largeTitle).bold()
            }

            GameOverButtonsView(
                rematchLabel: "Zagraj\njeszcze raz",
                rematchColor: .blue,
                rematchDisabled: false,
                onRematch: { gameManager.requestLocalRematch() },
                onQuit: { gameManager.quitLocalGame() }
            )
        }
    }
}
