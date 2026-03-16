import Foundation
import MultipeerConnectivity

// MARK: - Sieć i Multipeer
extension GameManager: MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {

    // MARK: - Konfiguracja Multipeer

    func setupMultipeer() {
        session = MCSession(peer: myPeerId, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
        advertiser = MCNearbyServiceAdvertiser(peer: myPeerId, discoveryInfo: nil, serviceType: serviceType)
        advertiser.delegate = self
        browser = MCNearbyServiceBrowser(peer: myPeerId, serviceType: serviceType)
        browser.delegate = self
    }

    // MARK: - Matchmaking
    func startMatchmaking() {
        peers.removeAll()
        advertiser.startAdvertisingPeer()
        browser.startBrowsingForPeers()
        currentScreen = .matchmaking
    }

    func stopMatchmaking() {
        advertiser.stopAdvertisingPeer()
        browser.stopBrowsingForPeers()
    }

    func disconnect() {
        session.disconnect()
        stopMatchmaking()
        stopTimer()
        isConnected = false
        isWaitingForResponse = false
        currentScreen = .menu
    }

    // MARK: - Zaproszenia

    func invitePeer(_ peer: MCPeerID) {
        invitedPeerName = peer.displayName
        isWaitingForResponse = true
        hasCanceledInvite = false
        browser.invitePeer(peer, to: session, withContext: nil, timeout: 10)
        localPlayer = .x
    }

    func cancelInvitation() {
        isWaitingForResponse = false
        hasCanceledInvite = true
        session.disconnect()
        advertiser.stopAdvertisingPeer()
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if self.currentScreen == .matchmaking {
                self.advertiser.startAdvertisingPeer()
            }
        }
    }

    func acceptInvitation() {
        pendingInvitationHandler?(true, session)
        localPlayer = .o
        clearInvitation()
    }

    func declineInvitation() {
        pendingInvitationHandler?(false, nil)
        clearInvitation()
    }

    func clearInvitation() {
        pendingInvitationHandler = nil
        invitingPeerName = ""
        showInvitationAlert = false
    }

    // MARK: - Gra Sieciowa

    func makeNetworkMove(at index: Int) {
        guard board[index] == nil, winner == nil, !isDraw, currentPlayer == localPlayer else { return }
        processMove(index: index, player: localPlayer)
        sendAction(.move(index: index, player: localPlayer))
    }

    func requestNetworkRematch() {
        localWantsRematch = true
        sendAction(.requestRematch)
        checkRematchStatus()
    }

    func quitNetworkGame() {
        sendAction(.quitToMenu)
        disconnect()
    }

    private func checkRematchStatus() {
        if localWantsRematch && opponentWantsRematch { resetGame() }
    }

    // MARK: - Wysyłanie / Odbieranie Akcji

    func sendAction(_ action: NetworkAction) {
        if let data = try? JSONEncoder().encode(action), !session.connectedPeers.isEmpty {
            try? session.send(data, toPeers: session.connectedPeers, with: .reliable)
        }
    }

    func handleReceivedAction(_ action: NetworkAction) {
        DispatchQueue.main.async {
            switch action {
            case .move(let index, let player):
                self.processMove(index: index, player: player)
            case .requestRematch:
                self.opponentWantsRematch = true
                self.checkRematchStatus()
            case .quitToMenu:
                if self.currentScreen == .playingNetwork && self.winner == nil && !self.isDraw {
                    self.showOpponentQuitAlert = true
                } else if self.localWantsRematch {
                    self.showOpponentQuitAlert = true
                }
                self.disconnect()
            }
        }
    }

    // MARK: - MCSessionDelegate

    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                if self.hasCanceledInvite && peerID.displayName == self.invitedPeerName {
                    self.session.disconnect()
                    self.hasCanceledInvite = false
                    return
                }
                self.isConnected = true
                self.isWaitingForResponse = false
                self.hasCanceledInvite = false
                self.stopMatchmaking()
                self.currentScreen = .playingNetwork
                self.resetGame()

            case .notConnected:
                self.isConnected = false
                if self.isWaitingForResponse && peerID.displayName == self.invitedPeerName {
                    self.isWaitingForResponse = false
                    self.declinedPeerName = peerID.displayName
                    self.showDeclinedAlert = true
                } else if self.currentScreen == .playingNetwork {
                    self.showOpponentQuitAlert = true
                    self.disconnect()
                }

            case .connecting: break
            @unknown default: break
            }
        }
    }

    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        if let action = try? JSONDecoder().decode(NetworkAction.self, from: data) {
            handleReceivedAction(action)
        }
    }

    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}

    // MARK: - MCNearbyServiceAdvertiserDelegate

    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        DispatchQueue.main.async {
            self.invitingPeerName = peerID.displayName
            self.pendingInvitationHandler = invitationHandler
            self.showInvitationAlert = true
        }
    }

    // MARK: - MCNearbyServiceBrowserDelegate

    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        DispatchQueue.main.async {
            if !self.peers.contains(peerID) { self.peers.append(peerID) }
        }
    }

    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        DispatchQueue.main.async {
            self.peers.removeAll { $0 == peerID }
            if self.showInvitationAlert && peerID.displayName == self.invitingPeerName {
                self.showInvitationAlert = false
                self.pendingInvitationHandler?(false, nil)
                self.clearInvitation()
                self.showCanceledByInviterAlert = true
            }
        }
    }
}
