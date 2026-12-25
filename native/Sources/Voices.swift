import Cocoa
import AVFoundation

final class Voices {
    private var players: [Pal:AVAudioPlayer] = [:]
    private var nextClick: TimeInterval = 0
    var enabled = false {
        didSet { if !enabled { stop() } }
    }
    var ready: Bool { players.count == Pal.allCases.count }

    init() {
        for pal in Pal.allCases {
            guard let url = Bundle.main.url(forResource:pal.name,withExtension:"wav"),
                  let player = try? AVAudioPlayer(contentsOf:url) else { continue }
            players[pal] = player
        }
    }
    func stop() {
        for player in players.values where player.isPlaying { player.stop() }
        nextClick = 0
    }
    func call(_ pal:Pal, deliberate:Bool = false) {
        let now = ProcessInfo.processInfo.systemUptime
        guard enabled, deliberate || now >= nextClick, let player = players[pal] else { return }
        stop()
        player.currentTime = 0
        player.volume = deliberate ? 0.67 : 0.42
        if player.play() { nextClick = now+2.5 }
    }
    func playing(_ pal:Pal) -> Bool { players[pal]?.isPlaying == true }
    func elapsed(_ pal:Pal) -> TimeInterval { players[pal]?.currentTime ?? 0 }
}

extension Controller {
    @objc func changeSound(_ sender:NSSwitch) {
        voices.enabled = sender.state == .on
        syncStatusMenu()
        input = InputCounts()
    }

    // Exercise the actual switch, card actions, Speak button and click sound path.
    func verifyVoices() {
        let cards = pages[0].compactMap { $0 as? NSButton }
        let speak = pages[1][Pose.tricks.firstIndex(of:.speak)!] as! NSButton
        func enable(_ value:Bool) {
            sound.state = value ? .on : .off
            sound.sendAction(sound.action,to:sound.target)
        }
        func waitForPlayback(_ p:Pal) {
            RunLoop.main.run(until:Date(timeIntervalSinceNow:0.10))
            precondition(voices.playing(p) && voices.elapsed(p)>0)
            let deadline = ProcessInfo.processInfo.systemUptime + 1.25
            while voices.playing(p) && ProcessInfo.processInfo.systemUptime < deadline {
                RunLoop.main.run(until:Date(timeIntervalSinceNow:0.02))
            }
            precondition(!voices.playing(p))
        }
        precondition(voices.ready && !voices.enabled)
        for p in Pal.allCases {
            setPage(0)
            selectPal(cards[p.rawValue])
            enable(true)
            voices.call(p)
            waitForPlayback(p)
            voices.call(p)
            precondition(!voices.playing(p))
            setPage(1)
            playTrick(speak)
            waitForPlayback(p)
            enable(false)
            playTrick(speak)
            voices.call(p)
            precondition(!Pal.allCases.contains(where:voices.playing))
            print(p.name,"click, cooldown, Speak and mute passed")
        }
        enable(true)
        playTrick(speak)
        precondition(voices.playing(pal))
        enable(false)
        precondition(!voices.playing(pal))
        print("Mid-call mute passed")
    }
}
