//
//  AdMobConfig.swift
//  jugglingfruits
//

import Foundation

enum AdMobConfig {
    #if DEBUG
    // Google's public test units: Debug builds never request or click real ads.
    static let bannerAdUnitID = "ca-app-pub-3940256099942544/2435281174"
    static let interstitialAdUnitID = "ca-app-pub-3940256099942544/4411468910"
    static let rewardedAdUnitID = "ca-app-pub-3940256099942544/1712485313"
    #else
    static let bannerAdUnitID = "ca-app-pub-2782621432038890/4981476662"
    static let interstitialAdUnitID = "ca-app-pub-2782621432038890/6114953720"
    static let rewardedAdUnitID = "ca-app-pub-2782621432038890/5775725146"
    #endif

    static var isConfigured: Bool {
        guard !ScreenshotMode.isOn else { return false }
        guard let appID = Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") as? String else {
            return false
        }

        return appID.contains("~") && !appID.contains("REPLACE")
    }
}
