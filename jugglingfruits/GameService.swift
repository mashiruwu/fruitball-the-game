//
//  GameService.swift
//  fruitball
//
//  Created by Diego Henrick on 09/04/24.
//

import Foundation
import GameKit
import UIKit

/// Game Center sign-in, the leaderboard and score submission.
final class GameService {
    static let shared = GameService()

    let player = GKLocalPlayer.local
    static let leaderboardID = "leaderboard"

    /// The sign-in screen GameKit handed over while the player was signed out; shown again
    /// when they tap Ranking.
    private var pendingLoginController: UIViewController?

    func authenticate(_ completion: @escaping (_ error: String?) -> Void) {
        player.authenticateHandler = { [weak self] vc, error in
            DispatchQueue.main.async {
                guard let self else { return }
                if let vc {
                    // Signed out: GameKit gives us its sign-in screen to present.
                    self.pendingLoginController = vc
                    self.present(vc)
                    return
                }
                self.pendingLoginController = nil
                if let error {
                    completion(error.localizedDescription)
                    return
                }
                // A best score made while signed out reaches the leaderboard now.
                let best = UserDefaults.standard.integer(forKey: "highscore")
                if best > 0 { self.submitScore(best) }
                completion(nil)
            }
        }
    }

    func showLeaderboard() {
        if player.isAuthenticated {
            GKAccessPoint.shared.trigger(state: .leaderboards) {}
        } else if let vc = pendingLoginController {
            present(vc)
        } else if let url = URL(string: UIApplication.openSettingsURLString) {
            // Game Center sign-in was dismissed earlier and GameKit won't offer it again
            // this launch; Settings is where the player can sign in.
            UIApplication.shared.open(url)
        }
    }

    func submitScore(_ score: Int) {
        guard player.isAuthenticated else { return }
        GKLeaderboard.submitScore(score, context: 0, player: player, leaderboardIDs: [Self.leaderboardID]) { error in
            if let error { print("Game Center submit failed: \(error.localizedDescription)") }
        }
    }

    /// Older call sites pass the IDs; there is one leaderboard.
    func submitScore(_ score: Int, ids: [String], completion: @escaping () -> Void) {
        submitScore(score)
        completion()
    }

    private func present(_ vc: UIViewController) {
        Task { @MainActor in
            guard vc.presentingViewController == nil, let top = topViewController else { return }
            top.present(vc, animated: true)
        }
    }

    @MainActor private var topViewController: UIViewController? {
        var top = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }?
            .rootViewController
        while let presented = top?.presentedViewController, !presented.isBeingDismissed { top = presented }
        return top
    }
}
