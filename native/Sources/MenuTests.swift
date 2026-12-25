import Cocoa

extension Controller {
    // Dispatch the menu's target/actions through AppKit without synthesizing system input.
    func verifyMenu() {
        guard let menu = statusItem.menu, let icon = statusItem.button, let ticker = timer else {
            fatalError("Missing status item or ticker")
        }
        precondition(NSApp.activationPolicy() == .accessory && statusItem.isVisible)
        precondition(icon.image != nil && icon.window != nil)
        func entry(_ action:Selector, tag:Int? = nil) -> NSMenuItem {
            menu.items.first { $0.action == action && (tag == nil || $0.tag == tag) }!
        }
        func invoke(_ action:Selector, tag:Int? = nil) {
            let item = entry(action,tag:tag)
            precondition(item.isEnabled && item.target === self)
            menu.performActionForItem(at:menu.index(of:item))
        }
        func checkState(_ expected:Pal, on:Bool) {
            precondition(paused != on && panel.isVisible == on && pal == expected)
            precondition(entry(#selector(toggle)).title == (on ? "Turn Desktop Pal Off" : "Turn Desktop Pal On"))
            precondition(icon.image === expected.menuPortrait(paused:!on))
            precondition(icon.toolTip?.contains(expected.name) == true)
            precondition(on ? timer?.isValid == true : timer == nil)
            for p in Pal.allCases {
                let item = entry(#selector(selectMenuPal(_:)),tag:p.rawValue)
                precondition(item.title == p.name && item.image != nil)
                precondition(item.state == (p == expected ? .on : .off))
            }
        }
        checkState(.dog,on:true)
        let dismiss = Timer(timeInterval:0.35,repeats:false) { [unowned self] _ in
            precondition(self.desk.isHidden && self.trackingStatusMenu)
            self.statusItem.menu?.cancelTracking()
        }
        RunLoop.main.add(dismiss,forMode:.eventTracking)
        icon.performClick(nil)
        precondition(!dismiss.isValid && !trackingStatusMenu)
        update()
        window.performClose(nil)
        precondition(!window.isVisible && statusItem.isVisible && panel.isVisible)
        invoke(#selector(toggle))
        let frozen = time
        update()
        precondition(time == frozen && !ticker.isValid)
        checkState(.dog,on:false)
        invoke(#selector(selectMenuPal(_:)),tag:Pal.cat.rawValue)
        checkState(.cat,on:false)
        precondition(!window.isVisible)
        invoke(#selector(showSettings))
        precondition(window.isVisible && page == 2 && !pages[2][0].isHidden)
        let pause = preview.subviews.compactMap { $0 as? NSButton }.first { $0.action == #selector(toggle) }!
        pause.performClick(nil)
        checkState(.cat,on:true)
        pause.performClick(nil)
        checkState(.cat,on:false)
        window.performClose(nil)
        invoke(#selector(toggle))
        checkState(.cat,on:true)
        precondition(!window.isVisible)
        invoke(#selector(showPlayground))
        precondition(window.isVisible && page == 0 && !sound.isHidden)
        for active in [false,true] {
            invoke(#selector(toggle))
            for p in Pal.allCases {
                invoke(#selector(selectMenuPal(_:)),tag:p.rawValue)
                checkState(p,on:active)
                let other = Pal.allCases[(p.rawValue+1)%3]
                (pages[0][other.rawValue] as! NSButton).performClick(nil)
                checkState(other,on:active)
            }
        }
        invoke(#selector(toggleMenuSound))
        precondition(voices.enabled && sound.state == .on)
        sound.state = .off
        sound.sendAction(sound.action,to:sound.target)
        precondition(!voices.enabled && entry(#selector(toggleMenuSound)).state == .off)
        window.performClose(nil)
        invoke(#selector(toggle))
        checkState(.dog,on:false)
        portraitProofs()
        print("Status menu, pause/resume, character and sound sync, close and reopen passed")
        invoke(#selector(quit))
    }
}

private func portraitProofs() {
    for scale in [1,2,5] {
        let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:204*scale,pixelsHigh:56*scale,
            bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,
            bytesPerRow:0,bitsPerPixel:0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep:rep)!
        layer(0,0,CGFloat(scale),CGFloat(scale)) {
            for dark in [false,true] {
                let y:CGFloat = dark ? 0 : 28
                let appearance = NSAppearance(named:dark ? .darkAqua : .aqua)!
                appearance.performAsCurrentDrawingAppearance {
                    color(dark ? 0x222127 : 0xf5f5f7).setFill()
                    NSRect(x:0,y:y,width:204,height:28).fill()
                    for i in 0..<6 {
                        let image = Pal.allCases[i%3].menuPortrait(paused:i>=3)
                        precondition(!image.isTemplate && image.size == NSSize(width:22,height:18))
                        image.draw(at:NSPoint(x:CGFloat(6+i*34),y:y+5),from:.zero,operation:.sourceOver,fraction:1)
                    }
                }
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        let url = URL(fileURLWithPath:".build/Menu-\(scale)x.png")
        try! rep.representation(using:.png,properties:[:])!.write(to:url)
    }
}
