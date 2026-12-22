//
//  jugglingfruitsApp.swift
//  jugglingfruits
//
//  Created by Diego Henrick on 19/03/24.
//

import SwiftUI
import UIKit
import AVFAudio
import FacebookCore
import AppTrackingTransparency
import GoogleMobileAds

class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        configureAudioSession()

        ApplicationDelegate.shared.application(
            application,
            didFinishLaunchingWithOptions: launchOptions
        )
        return true
    }

    private func configureAudioSession() {
        do {
            // Ambient: game sounds mix with the person's music and stay quiet when the silent switch is on.
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        } catch {
            print("Failed to configure audio session: \(error.localizedDescription)")
        }
    }
          
    func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
        ApplicationDelegate.shared.application(
            app,
            open: url,
            sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
            annotation: options[UIApplication.OpenURLOptionsKey.annotation]
        )
    }
}




@main
struct jugglingfruitsApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @Environment(\.scenePhase) var scenePhase

    var body: some Scene {
        WindowGroup {
            StartViewNew().onChange(of: scenePhase) { newValue in
                if newValue == .active {
                    SFX.shared.resume()
                    // Screenshot mode shows no ads and no permission prompts.
                    guard !ScreenshotMode.isOn else { return }
                    // Consent form first, then the tracking prompt, then ads.
                    AdMobManager.shared.startWhenReady(beforeStarting: requestDataPermission)
                }
            }
        }
    }
    
    func requestDataPermission(completion: @escaping () -> Void) {

                ATTrackingManager.requestTrackingAuthorization(completionHandler: { status in
                    switch status {
                    case .authorized:
                        // Tracking authorization dialog was shown
                        // and we are authorized
                        Settings.shared.isAdvertiserTrackingEnabled = true
                        Settings.shared.isAutoLogAppEventsEnabled = true
                        Settings.shared.isAdvertiserIDCollectionEnabled = true
                        
                        print("Authorized")
                    case .denied:
                        // Tracking authorization dialog was
                        // shown and permission is denied
                        
                        Settings.shared.isAdvertiserTrackingEnabled = false
                        Settings.shared.isAutoLogAppEventsEnabled = false
                        Settings.shared.isAdvertiserIDCollectionEnabled = false
                        print("Denied")
                    case .notDetermined:
                        // Tracking authorization dialog has not been shown
                        print("Not Determined")
                    case .restricted:
                        print("Restricted")
                    @unknown default:
                        print("Unknown")
                    }
                    completion()
                })
          
        }
}

// MARK: - Screenshot mode (DEBUG only)

/// Deterministic scenes for the App Store pictures: `-screenshotScene start|gameplay|players|fruit|gameover`,
/// plus `pause`, `ready` and `toast` for checking those overlays without tapping.
/// Coins, best score and players come from launch arguments too (`-coins 1240 -highscore 97 ...`),
/// which UserDefaults reads before the app's own values. Ads and prompts stay off in this mode.
enum ScreenshotMode {
    #if DEBUG
    static let scene: String? = UserDefaults.standard.string(forKey: "screenshotScene")
    #else
    static let scene: String? = nil
    #endif
    static var isOn: Bool { scene != nil }
}

// MARK: - Sound

/// The game's sound effects. All of them are synthesized here at launch (no audio files),
/// played through one AVAudioEngine with a small pool of voices so sounds can overlap.
enum SoundEffect: CaseIterable {
    case kick, perfect, splat, fruitChange, coin, tap
}

final class SFX: ObservableObject {
    static let shared = SFX()

    @Published var isMuted: Bool {
        didSet {
            UserDefaults.standard.set(isMuted, forKey: "soundMuted")
            if isMuted { voices.forEach { $0.stop() } }
        }
    }

    private var engine = AVAudioEngine()
    private var voices: [AVAudioPlayerNode] = []
    private var nextVoice = 0
    private var buffers: [SoundEffect: AVAudioPCMBuffer] = [:]
    private let format = AVAudioFormat(standardFormatWithSampleRate: Synth.rate, channels: 1)!

    private init() {
        isMuted = UserDefaults.standard.bool(forKey: "soundMuted")
        for effect in SoundEffect.allCases { buffers[effect] = Synth.buffer(effect, format: format) }
        buildEngine()
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(interrupted(_:)), name: AVAudioSession.interruptionNotification, object: nil)
        center.addObserver(self, selector: #selector(mediaServicesReset), name: AVAudioSession.mediaServicesWereResetNotification, object: nil)
    }

    private func buildEngine() {
        let center = NotificationCenter.default
        center.removeObserver(self, name: .AVAudioEngineConfigurationChange, object: nil)
        engine = AVAudioEngine()
        voices = (0..<6).map { _ in AVAudioPlayerNode() }
        nextVoice = 0
        for voice in voices {
            engine.attach(voice)
            engine.connect(voice, to: engine.mainMixerNode, format: format)
        }
        engine.mainMixerNode.outputVolume = 0.85
        center.addObserver(self, selector: #selector(engineChanged), name: .AVAudioEngineConfigurationChange, object: engine)
    }

    func play(_ effect: SoundEffect, volume: Float = 1) {
        guard !isMuted, let buffer = buffers[effect], startIfNeeded() else { return }
        let voice = voices[nextVoice]
        nextVoice = (nextVoice + 1) % voices.count
        voice.volume = volume
        voice.scheduleBuffer(buffer, at: nil, options: .interrupts)
        // The engine can stop between the check above and here (route change); playing then would throw.
        if !voice.isPlaying, engine.isRunning { voice.play() }
    }

    /// Called when the app becomes active again; the engine stops on interruptions and route changes.
    func resume() {
        guard !isMuted else { return }
        _ = startIfNeeded()
    }

    private func startIfNeeded() -> Bool {
        if engine.isRunning { return true }
        do {
            try engine.start()
            return true
        } catch {
            return false
        }
    }

    @objc private func engineChanged() {
        DispatchQueue.main.async { [weak self] in self?.resume() }
    }

    /// After a media services reset every engine and node is invalid: start over.
    @objc private func mediaServicesReset() {
        DispatchQueue.main.async { [weak self] in
            self?.buildEngine()
            self?.resume()
        }
    }

    @objc private func interrupted(_ note: Notification) {
        guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              AVAudioSession.InterruptionType(rawValue: raw) == .ended else { return }
        DispatchQueue.main.async { [weak self] in self?.resume() }
    }
}

/// Tiny synthesizer for the effects: sine sweeps, filtered noise and short chimes.
enum Synth {
    static let rate: Double = 44_100

    static func buffer(_ effect: SoundEffect, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let samples = render(effect)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count)),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        samples.withUnsafeBufferPointer { channel.update(from: $0.baseAddress!, count: samples.count) }
        return buffer
    }

    static func render(_ effect: SoundEffect) -> [Float] {
        switch effect {
        case .kick:
            // A soft, round thud with a little leathery click.
            return normalize(mix(sweep(from: 210, to: 70, duration: 0.13, glide: 28, decay: 26),
                                 noise(duration: 0.025, decay: 160, cutoff: 3200, gain: 0.35)), peak: 0.85)
        case .perfect:
            let chime = mix(note(1318.5, at: 0.03, duration: 0.25, decay: 14, gain: 0.5),
                            note(1975.5, at: 0.09, duration: 0.3, decay: 11, gain: 0.45))
            return normalize(mix(render(.kick), chime), peak: 0.9)
        case .splat:
            // Wet squelch: noise closing down from bright to dull, over a falling low tone.
            return normalize(mix(noise(duration: 0.34, decay: 11, cutoff: 3600, cutoffEnd: 260, gain: 0.9),
                                 sweep(from: 150, to: 45, duration: 0.3, glide: 9, decay: 12, gain: 0.7)), peak: 0.85)
        case .fruitChange:
            return normalize(mix(note(523.25, at: 0, duration: 0.12, decay: 18, gain: 0.5, bright: 0.35),
                                 note(659.25, at: 0.07, duration: 0.12, decay: 18, gain: 0.5, bright: 0.35),
                                 note(783.99, at: 0.14, duration: 0.22, decay: 12, gain: 0.55, bright: 0.35)), peak: 0.7)
        case .coin:
            return normalize(mix(note(987.77, at: 0, duration: 0.08, decay: 10, gain: 0.5, bright: 0.45),
                                 note(1318.5, at: 0.075, duration: 0.32, decay: 9, gain: 0.55, bright: 0.45)), peak: 0.7)
        case .tap:
            return normalize(sweep(from: 760, to: 430, duration: 0.05, glide: 60, decay: 70), peak: 0.45)
        }
    }

    /// Sine whose pitch glides exponentially from `from` to `to`.
    private static func sweep(from: Double, to: Double, duration: Double, glide: Double, decay: Double, gain: Float = 1) -> [Float] {
        let count = Int(duration * rate)
        var phase = 0.0
        return (0..<count).map { i in
            let t = Double(i) / rate
            let f = to + (from - to) * exp(-t * glide)
            phase += 2 * .pi * f / rate
            return Float(sin(phase) * envelope(t, decay: decay, duration: duration)) * gain
        }
    }

    /// A bell-ish note: sine plus a little of the third harmonic for brightness.
    private static func note(_ f: Double, at start: Double, duration: Double, decay: Double, gain: Float, bright: Double = 0.15) -> [Float] {
        let offset = Int(start * rate)
        let count = Int(duration * rate)
        var out = [Float](repeating: 0, count: offset + count)
        for i in 0..<count {
            let t = Double(i) / rate
            let w = 2 * .pi * f * t
            out[offset + i] = Float((sin(w) + bright * sin(3 * w)) * envelope(t, decay: decay, duration: duration)) * gain
        }
        return out
    }

    /// White noise through a one-pole low-pass whose cutoff can slide down.
    private static func noise(duration: Double, decay: Double, cutoff: Double, cutoffEnd: Double? = nil, gain: Float) -> [Float] {
        let count = Int(duration * rate)
        var seed: UInt32 = 0x9E3779B9
        var y = 0.0
        return (0..<count).map { i in
            let t = Double(i) / rate
            seed = seed &* 1_664_525 &+ 1_013_904_223
            let x = Double(seed >> 8) / Double(1 << 24) * 2 - 1
            let fc = cutoffEnd.map { cutoff * pow($0 / cutoff, t / duration) } ?? cutoff
            y += (1 - exp(-2 * .pi * fc / rate)) * (x - y)
            return Float(y * envelope(t, decay: decay, duration: duration)) * gain
        }
    }

    /// 3 ms attack, exponential decay, 10 ms fade at the end so nothing clicks.
    private static func envelope(_ t: Double, decay: Double, duration: Double) -> Double {
        min(1, t / 0.003) * exp(-t * decay) * min(1, (duration - t) / 0.01)
    }

    private static func mix(_ parts: [Float]...) -> [Float] {
        var out = [Float](repeating: 0, count: parts.map(\.count).max() ?? 0)
        for part in parts { for (i, v) in part.enumerated() { out[i] += v } }
        return out
    }

    private static func normalize(_ samples: [Float], peak: Float) -> [Float] {
        let top = samples.map(abs).max() ?? 1
        return top > 0 ? samples.map { $0 / top * peak } : samples
    }
}
