import Cocoa

final class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}

final class Canvas: NSView {
    override var isFlipped: Bool { true }
    var onToy: ((CGPoint,Bool)->Void)?
    override func mouseDown(with event:NSEvent) { mouseDragged(with:event) }
    override func mouseDragged(with event:NSEvent) {
        let point = convert(event.locationInWindow,from:nil)
        onToy?(CGPoint(x:point.x-field.minX,y:point.y-field.minY),false)
    }
    override func mouseUp(with event:NSEvent) { onToy?(.zero,true) }
    var render: () -> Void = {}
    override func draw(_ dirtyRect: NSRect) { render() }
}

final class Controller: NSObject, NSApplicationDelegate {
    let panel = FloatingPanel(contentRect:NSRect(x:0,y:0,width:76,height:76),
                              styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    let window = NSWindow(contentRect:NSRect(x:0,y:0,width:460,height:638),
                          styleMask:[.titled,.closable,.miniaturizable,.fullSizeContentView],backing:.buffered,defer:false)
    let desk = Canvas(), preview = Canvas()
    let statusItem = NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
    var trackingStatusMenu = false
    private(set) var pal = Pal.dog
    var size: CGFloat = 76
    private(set) var paused = false
    var desktop = Motion(), play = Motion()
    var timer: Timer?
    var previous = ProcessInfo.processInfo.systemUptime
    var time: CGFloat = 1
    var input = InputCounts()
    var settings = Behavior()
    var shake = Gestures()
    var scrollReady:CGFloat = 0
    var caughtUntil:CGFloat = 0
    var lastDraw:CGFloat = 0
    var page = 0
    var pages: [[NSView]] = [[],[],[]]
    var toy = Toy()
    let sound = NSSwitch()
    let voices = Voices()
    var smoke = false

    func button(_ rect:CGRect,_ title:String,_ action:Selector,_ tag:Int = 0) {
        let b = NSButton(frame:rect)
        b.title = title
        b.isTransparent = true
        b.setAccessibilityLabel(title)
        b.target = self
        b.action = action
        b.tag = tag
        preview.addSubview(b)
    }
    func applicationDidFinishLaunching(_ notification: Notification) {
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle,.stationary]
        panel.contentView = desk
        desk.render = { [unowned self] in
            NSColor.clear.setFill()
            desk.bounds.fill(using:.copy)
            drawPal(pal,desktop,time,desk.bounds)
        }
        window.isReleasedWhenClosed = false
        window.collectionBehavior.insert(.moveToActiveSpace)
        window.title = "Pocket Pals"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.appearance = NSAppearance(named:.aqua)
        window.backgroundColor = color(0xfffcf4)
        window.contentView = preview
        preview.render = { [unowned self] in scene(pal,play,time,size,paused,page:page,toy:toy) }
        for p in Pal.allCases { button(card(p.rawValue),p.name+" "+p.kind,#selector(selectPal(_:)),p.rawValue) }
        let slider = NSSlider(value:Double(size),minValue:40,maxValue:124,target:self,action:#selector(resizePet(_:)))
        slider.frame = CGRect(x:104,y:475,width:261,height:26)
        slider.trackFillColor = color(green)
        slider.setAccessibilityLabel("Pet size")
        preview.addSubview(slider)
        sound.frame = CGRect(x:390,y:520,width:46,height:26)
        sound.setAccessibilityLabel("Animal sounds")
        sound.target = self
        sound.action = #selector(changeSound(_:))
        sound.toolTip = "Play a short animal call on clicks and Speak"
        preview.addSubview(sound)
        setupPages()
        button(CGRect(x:24,y:581,width:297,height:39),"Pause or resume",#selector(toggle))
        button(CGRect(x:332,y:581,width:104,height:39),"Quit",#selector(quit))
        let menu = NSMenu()
        let item = menu.addItem(withTitle:"Pocket Pals",action:nil,keyEquivalent:"")
        let actions = NSMenu()
        item.submenu = actions
        actions.addItem(withTitle:"Show Playground",action:#selector(show),keyEquivalent:"1").target = self
        actions.addItem(withTitle:"Pause or Resume",action:#selector(toggle),keyEquivalent:"p").target = self
        actions.addItem(withTitle:"Close Playground",action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
        actions.addItem(withTitle:"Quit Pocket Pals",action:#selector(quit),keyEquivalent:"q").target = self
        NSApp.mainMenu = menu
        installStatusMenu()
        window.center()
        update()
        panel.orderFrontRegardless()
        if CommandLine.arguments.contains("--voices") {
            verifyVoices()
            quit()
            return
        }
        if smoke {
            window.orderFront(nil)
            window.display()
            panel.display()
            precondition(panel.ignoresMouseEvents && !panel.canBecomeKey && panel.isVisible && window.isVisible)
            let bitmap = preview.bitmapImageRepForCachingDisplay(in:preview.bounds)!
            preview.cacheDisplay(in:preview.bounds,to:bitmap)
            try! bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:".build/playground.png"))
            precondition(voices.ready && sound.state == .off)
            let buttons = preview.subviews.compactMap { $0 as? NSButton }
            for p in Pal.allCases {
                let r = card(p.rawValue)
                let button = buttons.first { $0.frame == r }!
                precondition(preview.hitTest(preview.convert(CGPoint(x:r.midX,y:r.midY),to:preview.superview)) === button)
                button.performClick(nil)
                precondition(pal == p)
            }
            let slider = preview.subviews.compactMap { $0 as? NSSlider }.first!
            slider.doubleValue = 124
            slider.sendAction(slider.action,to:slider.target)
            update()
            precondition(panel.frame.width == 124)
            setPage(1)
            for (index,view) in pages[1].enumerated() {
                (view as? NSButton)?.performClick(nil)
                update()
                precondition(play.pose == Pose.tricks[index])
            }
            setPage(2)
            for case let picker as NSPopUpButton in pages[2] {
                picker.selectItem(at:0)
                picker.sendAction(picker.action,to:picker.target)
            }
            precondition(settings.bedtime == 3 && settings.follow == 6 && settings.speed == 0.5)
            setPage(0)
            precondition(!slider.isHidden && !sound.isHidden)
            toggle()
            precondition(!panel.isVisible)
            toggle()
            precondition(panel.isVisible)
            print("Window smoke test passed")
            quit()
            return
        }
        show()
        if CommandLine.arguments.contains("--review") {
            // Capture only this window's view tree, after the normal event loop draws it.
            for p in Pal.allCases {
                DispatchQueue.main.asyncAfter(deadline:.now()+Double(p.rawValue)*1.4+0.25) {
                    let button = self.preview.subviews.compactMap { $0 as? NSButton }.first { $0.frame == card(p.rawValue) }!
                    button.performClick(nil)
                }
                DispatchQueue.main.asyncAfter(deadline:.now()+Double(p.rawValue)*1.4+0.52) {
                    self.setPage(p.rawValue)
                    self.play.perform([Pose.nap,.wave,.sit][p.rawValue],at:self.time)
                }
                DispatchQueue.main.asyncAfter(deadline:.now()+Double(p.rawValue)*1.4+0.85) {
                    precondition(self.window.isVisible && self.pal == p)
                    let view = self.preview.superview!
                    view.displayIfNeeded()
                    let bitmap = view.bitmapImageRepForCachingDisplay(in:view.bounds)!
                    view.cacheDisplay(in:view.bounds,to:bitmap)
                    let url = URL(fileURLWithPath:".build/Playtime-\(p.name).png")
                    try! bitmap.representation(using:.png,properties:[:])!.write(to:url,options:.atomic)
                    print("Captured",p.name,self.window.windowNumber)
                }
            }
            DispatchQueue.main.asyncAfter(deadline:.now()+5) { self.quit() }
        }
        startTicker()
        if CommandLine.arguments.contains("--menu-test") {
            DispatchQueue.main.async { self.verifyMenu() }
        }
    }
    @objc func selectPal(_ sender:NSButton) {
        if let character = Pal(rawValue:sender.tag) { choose(character) }
    }
    func choose(_ character:Pal) {
        voices.stop()
        pal = character
        syncStatusMenu()
        play.perform(.leap,at:time)
        desktop.perform(.leap,at:time)
        input = InputCounts()
        preview.needsDisplay = true
    }
    @objc func resizePet(_ sender:NSSlider) {
        size = CGFloat(sender.doubleValue.rounded())
        preview.needsDisplay = true
    }
    private func startTicker() {
        guard timer == nil else { return }
        let ticker = Timer(timeInterval:1/60,repeats:true) { [weak self] _ in self?.update() }
        RunLoop.main.add(ticker,forMode:.common)
        timer = ticker
    }
    @objc func toggle() {
        paused.toggle()
        syncStatusMenu()
        if paused {
            voices.stop()
            timer?.invalidate()
            timer = nil
            panel.orderOut(nil)
        } else {
            startTicker()
            desktop = Motion()
            previous = ProcessInfo.processInfo.systemUptime
            input = InputCounts()
            update()
            panel.orderFrontRegardless()
        }
        preview.needsDisplay = true
    }
    @objc func show() {
        NSApp.activate(ignoringOtherApps:true)
        if window.isMiniaturized { window.deminiaturize(nil) }
        window.makeKeyAndOrderFront(nil)
    }
    @objc func quit() { NSApp.terminate(nil) }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool) -> Bool {
        show()
        return true
    }
    func update() {
        guard !paused && !trackingStatusMenu else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let dt = now-previous
        previous = now
        time += dt
        let point = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where:{ $0.frame.contains(point) }) ?? NSScreen.main else { return }
        let response = reaction(at:point)
        desktop.tick(pointer:point,bounds:screen.frame,size:size,now:time,dt:dt,reaction:response,settings:settings)
        let pos = desktop.position
        let frame = CGRect(x:round(pos.x-size/2),y:round(pos.y-size/2),width:size,height:size)
        if frame != panel.frame { panel.setFrame(frame,display:false) }
        let local = preview.convert(window.convertPoint(fromScreen:point),from:nil)
        let inside = window.isKeyWindow && window.isVisible && !window.isMiniaturized && field.contains(local)
        desk.isHidden = inside
        let caught = toy.advance(dt)
        if caught { caughtUntil = time+Pose.pounce.duration/settings.speed }
        let chase = toy.held || toy.thrown || time < caughtUntil
        let target = chase ? CGPoint(x:toy.point.x,y:field.height-toy.point.y) : inside ? CGPoint(x:local.x-field.minX,y:field.maxY-local.y) :
                     CGPoint(x:field.width/2+(size+40)*0.43+6,y:field.height/2+(size+40)*0.28+8)
        play.tick(pointer:target,bounds:CGRect(x:0,y:16,width:field.width,height:field.height-16),size:size+40,now:time,dt:dt,reaction:caught ? .pounce : inside && !chase ? response : nil,settings:settings)
        if desktop.pose == .nap && play.pose == .nap && time-lastDraw < 1/15 { return }
        lastDraw = time
        desk.needsDisplay = true
        if window.isVisible && !window.isMiniaturized { preview.needsDisplay = true }
    }
}
