import Foundation

// MARK: - Ekrany Aplikacji
enum AppScreen {
    case menu
    case matchmaking
    case playingNetwork
    case playingLocal
}

// MARK: - Gracz
enum Player: String, Codable {
    case x = "X"
    case o = "O"

    mutating func toggle() {
        self = self == .x ? .o : .x
    }
}

// MARK: - Akcje Sieciowe
enum NetworkAction: Codable {
    case move(index: Int, player: Player)
    case requestRematch
    case quitToMenu
}
