import AVFoundation

final class GameAudio: NSObject {
    private let queue = DispatchQueue(label: "flapee.audio", qos: .userInitiated)
    private var players = [String: AVAudioPlayer]()
    private var bags = [String: [Int]]()
    private var track: String? = "theme"
    private var active = false
    private var generation = 0
    private var enabled = false
    private var streamVolume: Float = 0

    override init() {
        super.init()
        NotificationCenter.default.addObserver(self, selector: #selector(interruption),
            name: AVAudioSession.interruptionNotification, object: nil)
    }

    @objc private func interruption(_ note: Notification) {
        guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt else { return }
        let reason = note.userInfo?[AVAudioSessionInterruptionReasonKey] as? UInt
        let suspended: Bool
        if #available(iOS 16, *) {
            suspended = false
        } else {
            suspended = reason == AVAudioSession.InterruptionReason.appWasSuspended.rawValue
        }
        queue.async { [self] in
            if raw == AVAudioSession.InterruptionType.began.rawValue {
                pauseAudio()
                // iOS 15 may deliver the suspension notice after foregrounding.
                if suspended { resumeAudio() }
            } else if raw == AVAudioSession.InterruptionType.ended.rawValue {
                // Ambient game audio follows the active scene, even without a resume hint.
                resumeAudio()
            }
        }
    }

    func running(_ value: Bool) {
        queue.async { [self] in
            guard active != value else { return }
            active = value
            // An interruption may have no matching end. Ask the session on re-entry.
            if active { resumeAudio() }
            else { pauseAudio() }
        }
    }

    private func pauseAudio() {
        generation += 1
        let wasEnabled = enabled
        enabled = false
        for p in players.values where p.isPlaying { p.pause() }
        if wasEnabled && !active {
            do { try AVAudioSession.sharedInstance().setActive(false) }
            catch {
                #if DEBUG
                NSLog("Audio deactivation %@", error.localizedDescription)
                #endif
            }
        }
    }

    private func resumeAudio(attempt: Int = 0) {
        guard active && !enabled else { return }
        generation += 1
        let request = generation
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient)
            try session.setActive(true)
            enabled = true
            let musicReady = track.map { startLoop(player($0)) } ?? true
            let streamReady = applyStreamVolume()
            if musicReady && streamReady { return }
        } catch {
            #if DEBUG
            NSLog("Audio session %@", error.localizedDescription)
            #endif
        }

        // Unlock can precede session availability. Never retry across a pause.
        guard attempt < 3 else { return }
        queue.asyncAfter(deadline: .now() + [0.25, 0.75, 2.0][attempt]) { [weak self] in
            guard let self, self.generation == request else { return }
            self.enabled = false
            self.resumeAudio(attempt: attempt + 1)
        }
    }

    private func startLoop(_ player: AVAudioPlayer?) -> Bool {
        guard let player else { return false }
        return player.isPlaying || player.play()
    }

    private func player(_ name: String) -> AVAudioPlayer? {
        if let cached = players[name] { return cached }
        guard let url = Bundle.main.url(forResource: name, withExtension: "m4a"),
              let p = try? AVAudioPlayer(contentsOf: url) else {
            #if DEBUG
            NSLog("Cannot load %@", name)
            #endif
            return nil
        }
        if name.hasPrefix("theme") || name == "piss" || name == "heartbeat" { p.numberOfLoops = -1 }
        p.volume = name == "theme-muted" ? 0.5 : 1
        players[name] = p
        return p
    }

    func music(_ name: String?) {
        queue.async { [self] in
            guard track != name else { return }
            if let old = track {
                if name == "heartbeat" && old == "theme-muted" {
                    players[old]?.pause()
                } else {
                    players[old]?.stop()
                    players[old]?.currentTime = 0
                }
                if old == "heartbeat" && name != "theme-muted" { players["theme-muted"]?.currentTime = 0 }
            }
            track = name
            if enabled, let name { player(name)?.play() }
        }
    }

    func effect(_ name: String, variants: Int = 1) {
        queue.async { [self] in
            guard enabled else { return }
            var key = name
            if variants > 1 {
                if bags[name]?.isEmpty != false { bags[name] = (1...variants).shuffled() }
                if let index = bags[name]?.popLast() { key += String(index) }
            }
            guard let p = player(key) else { return }
            p.currentTime = 0
            p.play()
        }
    }

    func stream(_ volume: Float) {
        queue.async { [self] in
            streamVolume = volume
            applyStreamVolume()
        }
    }

    // Volume can change while the session is interrupted.
    @discardableResult
    private func applyStreamVolume() -> Bool {
        guard enabled else { return false }
        if streamVolume == 0 {
            players["piss"]?.stop()
            players["piss"]?.currentTime = 0
            return true
        }
        let p = player("piss")
        p?.volume = streamVolume
        return startLoop(p)
    }
}
