import Foundation
import GameKit

@MainActor
final class GameCenterManager: ObservableObject {
    @Published private(set) var isAuthenticated = false

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] _, error in
            Task { @MainActor in
                self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
                if let error { print("Game Center: \(error)") }
            }
        }
    }

    func submit(score: Int, leaderboardID: String) {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        GKLeaderboard.submitScore(score, context: 0,
                                  player: GKLocalPlayer.local,
                                  leaderboardIDs: [leaderboardID]) { error in
            if let error { print("Leaderboard submission failed: \(error)") }
        }
    }
}
