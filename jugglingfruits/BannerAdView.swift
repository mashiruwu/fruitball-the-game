//
//  BannerAdView.swift
//  jugglingfruits
//

import GoogleMobileAds
import SwiftUI

struct BannerAdView: UIViewControllerRepresentable {
    let width: CGFloat
    /// Loads only after the consent form and the SDK start, and only if consent allows ads.
    @ObservedObject private var ads = AdMobManager.shared

    init(width: CGFloat) { self.width = width }

    func makeUIViewController(context: Context) -> BannerAdViewController {
        BannerAdViewController(width: width)
    }

    func updateUIViewController(_ uiViewController: BannerAdViewController, context: Context) {
        uiViewController.update(width: width, canLoad: ads.isReadyForAds)
    }
}

final class BannerAdViewController: UIViewController {
    private let bannerView = BannerView()
    private var width: CGFloat
    private var loadedWidth: CGFloat?
    private var canLoad = false

    init(width: CGFloat) {
        self.width = width
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .clear

        guard AdMobConfig.isConfigured else { return }

        bannerView.adUnitID = AdMobConfig.bannerAdUnitID
        bannerView.rootViewController = self
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bannerView)

        NSLayoutConstraint.activate([
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        loadIfPossible()
    }

    func update(width: CGFloat, canLoad: Bool) {
        self.width = width
        self.canLoad = canLoad
        loadIfPossible()
    }

    /// SwiftUI can update before the view loads, so both paths end here.
    private func loadIfPossible() {
        guard canLoad, AdMobConfig.isConfigured, isViewLoaded, loadedWidth != width else { return }
        loadedWidth = width
        bannerView.adSize = currentOrientationAnchoredAdaptiveBanner(width: width)
        bannerView.load(Request())
    }
}
