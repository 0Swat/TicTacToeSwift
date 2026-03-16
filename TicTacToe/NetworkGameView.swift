import SwiftUI

// MARK: - Gra Sieciowa
struct NetworkGameView: View {
    @ObservedObject var gameManager: GameManager

    private var rematchButtonText: String {
        if gameManager.localWantsRematch { return "Czekam..." }
        if gameManager.opponentWantsRematch { return "Przeciwnik prosi o rewanż!" }
        return "Zagraj jeszcze raz"
    }

    private var rematchButtonColor: Color {
        if gameManager.localWantsRematch { return .gray }
        if gameManager.opponentWantsRematch { return .green }
        return .blue
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Grasz jako: \(gameManager.localPlayer.rawValue)")
                .font(.headline)

            TimerView(timeRemaining: gameManager.timeRemaining)

            Text(gameManager.currentPlayer == gameManager.localPlayer ? "Twój ruch!" : "Ruch przeciwnika...")
                .font(.title3)

            BoardView(board: gameManager.board) { index in
                gameManager.makeNetworkMove(at: index)
            }

            if gameManager.winner == nil && !gameManager.isDraw {
                surrenderButton
            } else {
                gameOverView
            }

            Spacer()
        }
        .padding(.top)
    }

    private var surrenderButton: some View {
        Button(action: { gameManager.quitNetworkGame() }) {
            Text("Poddaj się")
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
                rematchLabel: rematchButtonText,
                rematchColor: rematchButtonColor,
                rematchDisabled: gameManager.localWantsRematch,
                onRematch: { gameManager.requestNetworkRematch() },
                onQuit: { gameManager.quitNetworkGame() }
            )
        }
    }
}
