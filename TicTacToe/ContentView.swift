import SwiftUI

// MARK: - Główny Widok
struct ContentView: View {
    @StateObject private var gameManager = GameManager()

    var body: some View {
        Group {
            switch gameManager.currentScreen {
            case .menu:        MainMenuView(gameManager: gameManager)
            case .matchmaking: MatchmakingView(gameManager: gameManager)
            case .playingNetwork: NetworkGameView(gameManager: gameManager)
            case .playingLocal:   LocalGameView(gameManager: gameManager)
            }
        }
        .onAppear {
            SoundManager.shared.playBackgroundMusic()
        }
        .alert("Przeciwnik opuścił grę", isPresented: $gameManager.showOpponentQuitAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Drugi gracz poddał się, zamknął grę lub odrzucił propozycję rewanżu.")
        }
        .alert("Zaproszenie do gry", isPresented: $gameManager.showInvitationAlert) {
            Button("Akceptuj") { gameManager.acceptInvitation() }
            Button("Odrzuć", role: .cancel) { gameManager.declineInvitation() }
        } message: {
            Text("Gracz \(gameManager.invitingPeerName) zaprasza Cię do gry.")
        }
        .alert("Zaproszenie odrzucone", isPresented: $gameManager.showDeclinedAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Gracz \(gameManager.declinedPeerName) odrzucił zaproszenie lub minął czas.")
        }
        .alert("Zaproszenie wygasło", isPresented: $gameManager.showCanceledByInviterAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Gracz wycofał zaproszenie lub opuścił sieć.")
        }
    }
}
