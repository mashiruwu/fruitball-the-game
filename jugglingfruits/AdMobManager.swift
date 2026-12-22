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

    private var interstitialAd: InterstitialAd?
    private var rewardedAd: RewardedAd?
    private var gameOverCount = 0

    private override init() {
        super.init()
    }

    private var hasStartedSDK = false
    private var isPreparing = false
    private var consentLookupFailed = false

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

        gatherConsent { [weak self] in
            beforeStarting {
                Task { @MainActor in
                    self?.startSDKIfAllowed()
                }
            }
        }
    }

    private func gatherConsent(completion: @escaping () -> Void) {
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { error in
            if let error {
                // Usually means no consent message is published in AdMob (Privacy & messaging).
                // Fall back to the pre-consent behavior so ads keep working.
                print("Consent info update failed: \(error.localizedDescription)")
                Task { @MainActor [weak self] in
                    self?.consentLookupFailed = true
                    completion()
                }
                return
            }

            Task { @MainActor in
                ConsentForm.loadAndPresentIfRequired(from: nil) { formError in
                    if let formError {
                        print("Consent form failed: \(formError.localizedDescription)")
                    }
                    Task { @MainActor in completion() }
                }
            }
        }
    }

    private func startSDKIfAllowed() {
        isPreparing = false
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
        ConsentInformation.shared.canRequestAds || consentLookupFailed
    }

    private var canLoadAds: Bool {
        AdMobConfig.isConfigured && hasStartedSDK && consentAllowsAds
    }

    func showInterstitialAfterGameOverIfNeeded() {
        guard canLoadAds else { return }

        gameOverCount += 1
        guard gameOverCount % 3 == 0 else { return }
        guard let rootViewController, let interstitialAd,
              (try? interstitialAd.canPresent(from: rootViewController)) != nil else {
            loadInterstitial()
            return
        }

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
                    return
                }

                print("Interstitial ad loaded")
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
                    return
                }

                ad?.fullScreenContentDelegate = self
                self?.rewardedAd = ad
                self?.rewardedAdIsReady = ad != nil
            }
        }
    }

    /// The top-most presented controller: the game is a full-screen cover over the start screen,
    /// and UIKit can't present an ad from a controller that's already presenting.
    private var rootViewController: UIViewController? {
        var top = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }?
            .rootViewController
        while let presented = top?.presentedViewController, !presented.isBeingDismissed { top = presented }
        return top
    }
}
