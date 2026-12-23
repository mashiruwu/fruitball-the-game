//
//  AdMobManager.swift
//  jugglingfruits
//

import GoogleMobileAds
import SwiftUI
import UserMessagingPlatform

@MainActor
final class AdMobManager: NSObject, ObservableObject, FullScreenContentDelegate {
    static let shared = AdMobManager()

    @Published private(set) var rewardedAdIsReady = false
    /// True once consent allows ads and the SDK has started; the banner waits for it.
    @Published private(set) var isReadyForAds = false
    /// True where the law asks for a way to change consent later (EEA, UK); shows a Privacy button.
    @Published private(set) var privacyOptionsRequired = false

    private var interstitialAd: InterstitialAd?
    private var rewardedAd: RewardedAd?
    private var gameOversSinceInterstitial = 0
    /// When the last full-screen ad closed; interstitials keep a gap after any full-screen ad.
    private var lastFullScreenAdDate: Date?
    private var rewardedRetry = 0
    private var interstitialRetry = 0
    private static let interstitialGap: TimeInterval = 90
    /// One interstitial for this many game overs; the first runs of a session stay ad-free.
    private static let gameOversPerInterstitial = 3

    private override init() {
        super.init()
    }

    private var hasStartedSDK = false
    private var isPreparing = false

    /// Runs the ad setup once per launch, in the order Google and Apple expect:
    /// 1. consent form (UMP) where the law requires it (EEA, UK, some US states)
    /// 2. `beforeStarting`, used for the App Tracking Transparency prompt
    /// 3. Mobile Ads SDK start and the first ad loads, only if consent allows ads
    ///
    /// Call it when the app becomes active; repeated calls are ignored while it runs
    /// or after the SDK has started.
    func startWhenReady(beforeStarting: @escaping (@escaping () -> Void) -> Void = { $0() }) {
        guard AdMobConfig.isConfigured else {
            print("AdMob App ID is missing. Replace GADApplicationIdentifier in Info.plist before loading ads.")
            return
        }
        guard !hasStartedSDK, !isPreparing else { return }
        isPreparing = true

        // Consent from an earlier launch still holds: start right away, as Google's sample does.
        if ConsentInformation.shared.canRequestAds { startSDKIfAllowed(keepPreparing: true) }

        gatherConsent { [weak self] in
            beforeStarting {
                Task { @MainActor in
                    self?.startSDKIfAllowed()
                }
            }
        }
    }

    private func gatherConsent(completion: @escaping () -> Void) {
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { [weak self] error in
            if let error {
                // Offline, or no consent message published in AdMob. Ads then follow the consent
                // saved from an earlier launch (`canRequestAds`), never a guess.
                print("Consent info update failed: \(error.localizedDescription)")
                Task { @MainActor in completion() }
                return
            }

            Task { @MainActor in
                ConsentForm.loadAndPresentIfRequired(from: nil) { [weak self] formError in
                    if let formError {
                        print("Consent form failed: \(formError.localizedDescription)")
                    }
                    Task { @MainActor in
                        self?.privacyOptionsRequired = ConsentInformation.shared.privacyOptionsRequirementStatus == .required
                        completion()
                    }
                }
            }
        }
    }

    private func startSDKIfAllowed(keepPreparing: Bool = false) {
        if !keepPreparing { isPreparing = false }
        guard consentAllowsAds, !hasStartedSDK else { return }
        hasStartedSDK = true

        MobileAds.shared.start { [weak self] _ in
            print("Mobile Ads SDK started")
            Task { @MainActor in
                self?.isReadyForAds = true
                self?.loadInterstitial()
                self?.loadRewarded()
            }
        }
    }

    private var consentAllowsAds: Bool {
        ConsentInformation.shared.canRequestAds
    }

    /// Reopens the consent form so people can change or withdraw their choice.
    func presentPrivacyOptions() {
        guard let rootViewController else { return }
        ConsentForm.presentPrivacyOptionsForm(from: rootViewController) { [weak self] error in
            if let error { print("Privacy options failed: \(error.localizedDescription)") }
            Task { @MainActor in
                guard let self else { return }
                if !ConsentInformation.shared.canRequestAds {
                    // Consent withdrawn: drop loaded ads and request no more.
                    self.interstitialAd = nil
                    self.rewardedAd = nil
                    self.rewardedAdIsReady = false
                    self.isReadyForAds = false
                } else if !self.hasStartedSDK {
                    self.startSDKIfAllowed()
                } else {
                    self.isReadyForAds = true
                    if self.rewardedAd == nil { self.loadRewarded() }
                    if self.interstitialAd == nil { self.loadInterstitial() }
                }
            }
        }
    }

    private var canLoadAds: Bool {
        AdMobConfig.isConfigured && hasStartedSDK && consentAllowsAds
    }

    func countGameOver() { gameOversSinceInterstitial += 1 }

    /// Called when the player asks for a new run, never over the result card or its Continue offer.
    func showInterstitialIfDue() {
        guard canLoadAds, gameOversSinceInterstitial >= Self.gameOversPerInterstitial else { return }
        // Never right after another full-screen ad (a rewarded continue, say).
        if let last = lastFullScreenAdDate, Date().timeIntervalSince(last) < Self.interstitialGap { return }
        guard let rootViewController, let interstitialAd,
              (try? interstitialAd.canPresent(from: rootViewController)) != nil else {
            loadInterstitial()
            return
        }

        gameOversSinceInterstitial = 0
        interstitialAd.present(from: rootViewController)
        self.interstitialAd = nil
        loadInterstitial()
    }

    /// Plays the rewarded ad and calls `onReward` once the person has earned it.
    /// A used ad can't be shown again, so it's dropped as soon as it's presented; a new one
    /// loads when it closes, whether or not the reward was earned.

    func showRewardedContinue(onReward: @escaping () -> Void) {
        guard canLoadAds else { return }
        guard let rootViewController, let rewardedAd,
              (try? rewardedAd.canPresent(from: rootViewController)) != nil else {
            // Expired or can't be shown: hide the Continue button until a fresh ad loads.
            self.rewardedAd = nil
            rewardedAdIsReady = false
            loadRewarded()
            return
        }

        self.rewardedAd = nil
        rewardedAdIsReady = false
        rewardedAd.present(from: rootViewController) {
            Task { @MainActor in onReward() }
        }
    }

    // MARK: FullScreenContentDelegate

    nonisolated func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        Task { @MainActor in
            self.lastFullScreenAdDate = Date()
            if ad is RewardedAd { self.loadRewarded() }
        }
    }

    nonisolated func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Ad failed to present: \(error.localizedDescription)")
        Task { @MainActor in
            if ad is RewardedAd { self.loadRewarded() } else { self.loadInterstitial() }
        }
    }

    func loadInterstitial() {
        guard canLoadAds else { return }

        InterstitialAd.load(
            with: AdMobConfig.interstitialAdUnitID,
            request: Request()
        ) { [weak self] ad, error in
            Task { @MainActor in
                if let error {
                    print("Failed to load interstitial ad: \(error.localizedDescription)")
                    self?.retry(\.interstitialRetry) { $0.loadInterstitial() }
                    return
                }

                print("Interstitial ad loaded")
                self?.interstitialRetry = 0
                ad?.fullScreenContentDelegate = self
                self?.interstitialAd = ad
            }
        }
    }

    func loadRewarded() {
        guard canLoadAds else { return }

        RewardedAd.load(
            with: AdMobConfig.rewardedAdUnitID,
            request: Request()
        ) { [weak self] ad, error in
            Task { @MainActor in
                if let error {
                    print("Failed to load rewarded ad: \(error.localizedDescription)")
                    self?.rewardedAdIsReady = false
                    self?.retry(\.rewardedRetry) { $0.loadRewarded() }
                    return
                }
                self?.rewardedRetry = 0

                ad?.fullScreenContentDelegate = self
                self?.rewardedAd = ad
                self?.rewardedAdIsReady = ad != nil
            }
        }
    }

    /// Tries a failed load again after 10, 30, then 60 seconds (offline at launch, no fill).
    private func retry(_ attempt: ReferenceWritableKeyPath<AdMobManager, Int>, _ load: @escaping (AdMobManager) -> Void) {
        let delays: [UInt64] = [10, 30, 60]
        guard self[keyPath: attempt] < delays.count else { return }
        let delay = delays[self[keyPath: attempt]]
        self[keyPath: attempt] += 1
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: delay * 1_000_000_000)
            if let self { load(self) }
        }
    }

    /// The top-most presented controller: the game is a full-screen cover over the start screen,
    /// and UIKit can't present an ad from a controller that's already presenting.
    var rootViewController: UIViewController? {
        var top = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }?
            .rootViewController
        while let presented = top?.presentedViewController, !presented.isBeingDismissed { top = presented }
        return top
    }
}
