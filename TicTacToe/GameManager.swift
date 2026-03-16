import Foundation
import Combine
import MultipeerConnectivity

// MARK: - Główny Menedżer Gry
class GameManager: NSObject, ObservableObject {

    @Published var currentScreen: AppScreen = .menu

    // Stan gry
    @Published var board: [Player?] = Array(repeating: nil, count: 9)
    @Published var currentPlayer: Player = .x
    @Published var winner: Player? = nil
    @Published var isDraw = false

    // Rewanż sieciowy
    @Published var localWantsRematch = false
    @Published var opponentWantsRematch = false
    @Published var showOpponentQuitAlert = false

    // Zaproszenia przychodzące
    @Published var showInvitationAlert = false
    @Published var invitingPeerName: String = ""
    @Published var showCanceledByInviterAlert = false
    var pendingInvitationHandler: ((Bool, MCSession?) -> Void)?

    // Zaproszenia wychodzące
    @Published var isWaitingForResponse = false
    @Published var invitedPeerName: String = ""
    @Published var showDeclinedAlert = false
    @Published var declinedPeerName: String = ""
    @Published var hasCanceledInvite = false

    // Połączenie
    @Published var isConnected = false
    @Published var peers: [MCPeerID] = []

    // Timer
    @Published var timeRemaining = 15
    var timer: Timer?

    // Multipeer
    let serviceType = "tictactoe"
    let myPeerId = MCPeerID(displayName: UIDevice.current.name)
    var session: MCSession!
    var advertiser: MCNearbyServiceAdvertiser!
    var browser: MCNearbyServiceBrowser!

    var localPlayer: Player = .x

    override init() {
        super.init()
        setupMultipeer()
    }

    // MARK: - Gra Lokalna

    func startLocalGame() {
        resetGame()
        currentScreen = .playingLocal
    }

    func makeLocalMove(at index: Int) {
        guard board[index] == nil, winner == nil, !isDraw else { return }
        processMove(index: index, player: currentPlayer)
    }

    func quitLocalGame() {
        stopTimer()
        currentScreen = .menu
    }

    func requestLocalRematch() {
        resetGame()
    }

    // MARK: - Logika Wspólna

    func processMove(index: Int, player: Player) {
        board[index] = player
        checkWinner()
        if winner == nil && !isDraw {
            currentPlayer.toggle()
            resetTimer()
        } else {
            stopTimer()
        }
    }

    func resetGame() {
        board = Array(repeating: nil, count: 9)
        currentPlayer = .x
        winner = nil
        isDraw = false
        localWantsRematch = false
        opponentWantsRematch = false
        resetTimer()
    }

    func checkWinner() {
        let winPatterns: Set<Set<Int>> = [
            [0, 1, 2], [3, 4, 5], [6, 7, 8],
            [0, 3, 6], [1, 4, 7], [2, 5, 8],
            [0, 4, 8], [2, 4, 6]
        ]
        for pattern in winPatterns {
            let pos = Array(pattern)
            if let first = board[pos[0]], first == board[pos[1]], first == board[pos[2]] {
                winner = first
                return
            }
        }
        if !board.contains(nil) { isDraw = true }
    }

    // MARK: - Timer

    func startTimer() {
        timeRemaining = 15
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.currentPlayer.toggle()
                    self.resetTimer()
                }
            }
        }
    }

    func stopTimer() { timer?.invalidate() }

    func resetTimer() { stopTimer(); startTimer() }
}
