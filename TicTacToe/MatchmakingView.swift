import SwiftUI
import MultipeerConnectivity

// MARK: - Wyszukiwanie Graczy
struct MatchmakingView: View {
    @ObservedObject var gameManager: GameManager

    var body: some View {
        VStack {
            HStack {
                Button("Wróć") { gameManager.disconnect() }
                Spacer()
            }.padding()

            Text("Szukanie graczy...")
                .font(.title)
                .padding(.top)

            if gameManager.isWaitingForResponse {
                waitingForResponseView
            } else if gameManager.peers.isEmpty {
                ProgressView().padding()
            } else {
                peerListView
            }

            Spacer()
        }
    }

    private var waitingForResponseView: some View {
        VStack(spacing: 20) {
            ProgressView().scaleEffect(1.5).padding()
            Text("Oczekiwanie na odpowiedź od gracza\n\(gameManager.invitedPeerName)...")
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
            Button("Anuluj zaproszenie") { gameManager.cancelInvitation() }
                .foregroundColor(.red)
                .padding(.top, 10)
        }
        .padding(.top, 40)
    }

    private var peerListView: some View {
        List(gameManager.peers, id: \.self) { peer in
            Button("Zaproś \(peer.displayName)") { gameManager.invitePeer(peer) }
        }
    }
}
