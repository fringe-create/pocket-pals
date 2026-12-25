import Cocoa

extension Controller: NSMenuDelegate {
    func installStatusMenu() {
        let menu = NSMenu(title:"Pocket Pals")
        menu.delegate = self
        menu.autoenablesItems = false
        @discardableResult
        func command(_ title:String, _ action:Selector, _ key:String = "") -> NSMenuItem {
            let item = menu.addItem(withTitle:title,action:action,keyEquivalent:key)
            item.target = self
            return item
        }

        let heading = menu.addItem(withTitle:"Pocket Pals",action:nil,keyEquivalent:"")
        heading.isEnabled = false
        command("Turn Desktop Pal Off",#selector(toggle),"p")
        menu.addItem(.separator())
        for character in Pal.allCases {
            let entry = command(character.name,#selector(selectMenuPal(_:)))
            entry.tag = character.rawValue
            entry.image = NSImage(size:NSSize(width:24,height:24),flipped:true) { _ in
                layer(0,0,0.2,0.2) { pet(character,.rest,1) }
                return true
            }
        }
        menu.addItem(.separator())
        command("Animal Sounds",#selector(toggleMenuSound))
        command("Show Playground",#selector(showPlayground),"1")
        command("Settings…",#selector(showSettings),",")
        menu.addItem(.separator())
        command("Quit Pocket Pals",#selector(quit),"q")
        statusItem.menu = menu
        syncStatusMenu()
    }

    func syncStatusMenu() {
        guard let menu = statusItem.menu else { return }
        let state = paused ? "Off" : "On"
        let description = "Pocket Pals · \(pal.name) · \(state)"
        statusItem.button?.image = pal.menuPortrait(paused:paused)
        statusItem.button?.toolTip = description
        statusItem.button?.setAccessibilityLabel(description)
        menu.items.first?.title = description
        for item in menu.items {
            switch item.action {
            case #selector(toggle):
                item.title = paused ? "Turn Desktop Pal On" : "Turn Desktop Pal Off"
                item.image = NSImage(systemSymbolName:paused ? "play.fill" : "pause.fill",
                                     accessibilityDescription:nil)
            case #selector(selectMenuPal(_:)):
                item.state = item.tag == pal.rawValue ? .on : .off
            case #selector(toggleMenuSound):
                item.state = sound.state
            default: break
            }
        }
    }

    @objc func selectMenuPal(_ sender:NSMenuItem) {
        if let character = Pal(rawValue:sender.tag) { choose(character) }
    }

    @objc func toggleMenuSound() {
        sound.state = sound.state == .on ? .off : .on
        changeSound(sound)
    }

    @objc func showPlayground() {
        setPage(0)
        show()
    }

    @objc func showSettings() {
        setPage(2)
        show()
    }

    // Keep the companion out from under the menu and discard menu clicks.
    func menuWillOpen(_ menu:NSMenu) {
        trackingStatusMenu = true
        desk.isHidden = true
    }

    func menuDidClose(_ menu:NSMenu) {
        input = InputCounts()
        previous = ProcessInfo.processInfo.systemUptime
        trackingStatusMenu = false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication) -> Bool { false }

    func applicationWillTerminate(_ notification:Notification) {
        timer?.invalidate()
        voices.stop()
        NSStatusBar.system.removeStatusItem(statusItem)
        if CommandLine.arguments.contains("--menu-test") { print("Quit action reached application termination") }
    }
}

// Point-sized portraits keep the identifying marks larger than a scaled desktop sprite.
// The two rims separate the silhouette from both bright and dark menu bars.
extension Pal {
    private static let portraits = allCases.map { character in
        [false,true].map { asleep in
            NSImage(size:NSSize(width:22,height:18),flipped:true) { _ in
                character.portrait(asleep:asleep)
                return true
            }
        }
    }

    func menuPortrait(paused:Bool) -> NSImage {
        Self.portraits[rawValue][paused ? 1 : 0]
    }

    private func portrait(asleep:Bool) {
        let dark = 0x301d23, milk = 0xfff6df
        let face: [CGFloat]
        let fur: Int
        switch self {
        case .dog:
            fur = 0xde8944
            face = [0,3, 3,3,4,4,6,5, 9,5,10,9,10,13, 10,16,7,16,6,14,
                    4,17, -4,17,-6,14, -7,16,-10,16,-10,13, -10,9,-9,5,-6,5, -4,4,-3,3,0,3]
        case .cat:
            fur = 0xff9d36
            face = [-8,10, -8,7,-8,1,-7,1, -6,1,-4,3,-3,4, -1,3.5,1,3.5,3,4,
                    4,3,6,1,7,1, 8,1,8,7,8,10, 9,18,-9,18,-8,10]
        case .dino:
            fur = 0x50c4a4
            face = [-7,6, -10,2,-8,2,-5,3, -6,0,-3,0.5,-1,3.5,
                    6,3,8,6,8,9, 11,19,-11,19,-8,9, -8,8,-8,7,-7,6]
        }
        func mirror(_ draw:()->Void) {
            for side: CGFloat in [-1,1] { layer(0,0,side,1,draw:draw) }
        }
        layer(11,0) {
            curve(face,nil,1.9,0xfff9e9)
            curve(face,fur,0.8,0x673b30)
            switch self {
            case .dog:
                curve([-1,3.4, 0,3.3,1,3.4,1,3.5, 0,10,5,10,5,13,
                       5,17,-5,17,-5,13, -5,10,0,10,-1,3.4],milk,0)
                mirror {
                    curve([5.5,5, 8,5,9.6,9,9.6,13, 9.6,16,5.5,15.3,6,12,
                           6.6,9,6,7,5.5,5],0x61362a,0)
                    oval(3.5,6.6,1,0.52,milk)
                }
                oval(0,12,1.6,1.15,dark)
                if !asleep { oval(0,14,0.95,1,0xed6372) }
            case .cat:
                mirror {
                    curve([4.5,4.8,7,1,7,3,7,6],0xffcfb0,0)
                    curve([2,4.4,2,5,2,5.5,1.8,6],nil,1,0xb74b1d)
                    curve([7.5,11,7,11,6.7,11.2,6,11.3],nil,1,0xb74b1d)
                    oval(1.1,13.4,2.1,1.7,milk)
                }
                curve([0,4,0,5,0,6,0,7],nil,1.35,0xb74b1d)
                oval(0,12.3,1,0.75,0x923c36)
            case .dino:
                curve([-6.8,5.6,-9,2,-8,2.7,-4.4,3.7,-6,0,-3,1,-1.6,3.7],0xe54662,0)
                oval(0,13,4.2,2.8,0xffdf9c)
                mirror {
                    oval(1.45,12,0.55,0.65,0x85452d)
                    oval(2.1,6,0.8,0.55,0x168270)
                }
                curve([-2,13.6,-1,14.5,1,14.5,2,13.6],nil,0.65,0x85452d)
            }
            mirror {
                let x: CGFloat = self == .dino ? 4.5 : 3.5
                oval(x+0.8,12.3,1,0.58,0xff887b)
                if asleep {
                    curve([x-1.4,9.7,x-0.8,11.1,x+0.8,11.1,x+1.4,9.7],nil,1.05,dark)
                } else {
                    oval(x,9.5,2.1,2.25,milk)
                    oval(x,9.5,1.65,1.85,dark)
                    oval(x-0.55,8.85,0.52,0.52,0xffffff)
                }
            }
        }
    }
}
