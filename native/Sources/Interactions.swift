import Cocoa

struct InputCounts {
    private var counts: [UInt32]
    static let types: [CGEventType] = [.leftMouseDown,.rightMouseDown,.otherMouseDown,.scrollWheel]
    init() {
        counts = Self.types.map { CGEventSource.counterForEventType(.combinedSessionState,eventType:$0) }
    }
    mutating func poll() -> Int? {
        let next = InputCounts()
        let changed = counts.indices.first { counts[$0] != next.counts[$0] }
        self = next
        return changed
    }
}

extension Controller {
    func setupPages() {
        pages[0] = preview.subviews
        for (i,title) in ["Pals","Tricks","Settings"].enumerated() {
            button(tabRect(i),title,#selector(changePage(_:)),i)
        }
        for (index,trick) in Pose.tricks.enumerated() {
            button(trickRect(index),trick.rawValue,#selector(playTrick(_:)),index)
            pages[1].append(preview.subviews.last!)
        }
        let items = [["3 seconds","5 seconds","10 seconds","30 seconds","Never"],
                     ["Relaxed","Normal","Snappy"],["Paws & hearts","Hearts","Speak","Off"],
                     ["Half speed","Normal","Fast"]]
        for (i,options) in items.enumerated() {
            let picker = NSPopUpButton(frame:CGRect(x:256,y:342+i*44,width:180,height:28),pullsDown:false)
            picker.addItems(withTitles:options)
            picker.selectItem(at:[1,1,0,1][i])
            picker.target = self
            picker.action = #selector(changeSetting(_:))
            picker.tag = i
            picker.setAccessibilityLabel(["Sleep delay","Follow speed","Click reaction","Animation speed"][i])
            preview.addSubview(picker)
            pages[2].append(picker)
        }
        let gestures = NSSwitch(frame:CGRect(x:390,y:518,width:46,height:26))
        gestures.setAccessibilityLabel("Scroll and shake")
        gestures.state = .on
        gestures.target = self
        gestures.action = #selector(toggleGestures(_:))
        preview.addSubview(gestures)
        pages[2].append(gestures)
        setPage(0)
        preview.onToy = { [weak self] point, release in
            guard let self, !self.paused else { return }
            if release {
                if self.toy.held { self.toy.release(self.time) }
            } else if self.toy.held || hypot(point.x-self.toy.point.x,point.y-self.toy.point.y)<21 {
                self.toy.drag(point,self.time)
            }
        }
    }
    func setPage(_ index:Int) {
        page = index
        for (i,views) in pages.enumerated() { for v in views { v.isHidden = index != i } }
        preview.needsDisplay = true
    }
    @objc func changePage(_ b:NSButton) { setPage(b.tag) }
    @objc func playTrick(_ b:NSButton) {
        guard !paused else { return }
        let trick = Pose.tricks[b.tag]
        play.perform(trick,at:time)
        desktop.perform(trick,at:time)
        input = InputCounts()
        if trick == .speak { voices.call(pal,deliberate:true) }
    }
    @objc func changeSetting(_ b:NSPopUpButton) {
        let i = b.indexOfSelectedItem
        switch b.tag {
        case 0: settings.bedtime = [3,5,10,30,.infinity][i]
        case 1: settings.follow = [6,12,24][i]
        case 2: settings.clicks = i
        default: settings.speed = [0.5,1,1.5][i]
        }
    }
    @objc func toggleGestures(_ b:NSSwitch) {
        settings.gestures = b.state == .on
        shake = Gestures()
    }
    func reaction(at point:CGPoint) -> Pose? {
        let event = input.poll()
        if let event, event<3 {
            // A control click should never trigger a second call or bark while muting.
            let local = preview.convert(window.convertPoint(fromScreen:point),from:nil)
            let onControl = window.isKeyWindow && window.isVisible && window.frame.contains(point) && !field.contains(local)
            if !onControl { voices.call(pal) }
            switch settings.clicks {
            case 0: return [.wave,.highFive,.leap][event]
            case 1: return .leap
            case 2: return .speak
            default: return nil
            }
        }
        guard settings.gestures else { return nil }
        if event == 3 && time > scrollReady {
            scrollReady = time+1.1/settings.speed
            return .roll
        }
        return shake.shake(x:point.x,time:time)
    }
}
