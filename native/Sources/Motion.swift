import Cocoa

enum Pose: String, CaseIterable {
    case rest = "Idle", walk = "Walk", run = "Run", sit = "Sit", yawn = "Yawn", nap = "Nap"
    case stretch = "Stretch", wave = "Left paw", highFive = "Right paw", leap = "Hearts"
    case roll = "Roll", wiggle = "Wiggle", speak = "Speak", wait = "Waiting", pounce = "Pounce"
    static let tricks: [Pose] = [.wave,.highFive,.leap,.speak,.wiggle,.roll,.pounce,.run,.wait,.sit,.stretch,.nap]
    var duration: CGFloat {
        switch self {
        case .leap: return 0.46
        case .wave,.highFive,.pounce: return 0.65
        case .roll,.speak,.stretch,.wiggle: return 0.95
        case .wait,.nap,.sit,.run: return 2.4
        default: return 1
        }
    }
}

struct Behavior {
    var bedtime: CGFloat = 5
    var follow: CGFloat = 12
    var gestures = true
    var clicks = 0
    var speed: CGFloat = 1
}

// Convert changes in aggregate event counts to one reaction per display tick.
struct Gestures {
    var direction = 0
    var reversals = 0
    var turn: CGFloat = -1
    var cooldown: CGFloat = -1
    var anchor: CGFloat?
    mutating func shake(x:CGFloat, time:CGFloat) -> Pose? {
        guard let base = anchor, time >= cooldown else { anchor = x; return nil }
        let delta = x-base
        guard abs(delta) > 18 else { return nil }
        anchor = x
        let sign = delta > 0 ? 1 : -1
        if time-turn > 0.36 { reversals = 0 }
        if sign != direction {
            direction = sign
            turn = time
            reversals += 1
        }
        if reversals >= 6 {
            reversals = 0
            cooldown = time+1
            return .roll
        }
        return reversals == 4 ? .wiggle : nil
    }
}

struct Motion {
    var position = CGPoint.zero
    var last: CGPoint?
    var activity: CGFloat = 0
    var left = false
    var pose = Pose.rest
    var jump: CGFloat = 0
    var phase: CGFloat = 0
    var animationTime: CGFloat = 1
    private var action: Pose?
    private var started: CGFloat = 0
    private var runningUntil: CGFloat = 0
    private var stillPoint: CGPoint?

    mutating func perform(_ trick:Pose, at time:CGFloat) {
        action = trick
        started = time
        activity = time
    }

    mutating func tick(pointer: CGPoint, bounds: CGRect, size: CGFloat,
                       now: CGFloat, dt: CGFloat, reaction: Pose? = nil, settings: Behavior = Behavior()) {
        let moved = stillPoint.map { hypot(pointer.x-$0.x,pointer.y-$0.y) >= 2 } ?? true
        if moved {
            if pose == .nap && action == nil { perform(.stretch,at:now) }
            activity = now
            stillPoint = pointer
        }
        if let reaction { perform(reaction,at:now) }
        if let last {
            if abs(pointer.x-last.x)>1.5 { left = pointer.x < last.x }
            if hypot(pointer.x-last.x,pointer.y-last.y) > max(6,dt*670) { runningUntil = now+0.16 }
        }
        let offset = size*0.43+6
        if pointer.x-offset < bounds.minX+size/2 { left = true }
        if pointer.x+offset > bounds.maxX-size/2 { left = false }
        let target = CGPoint(x:max(bounds.minX+size/2,min(bounds.maxX-size/2,pointer.x+(left ? offset : -offset))),
                             y:max(bounds.minY+size/2,min(bounds.maxY-size/2,pointer.y-size*0.28)))
        let dx = target.x-position.x, dy = target.y-position.y
        let distance = hypot(dx,dy)
        let snap = last == nil || !bounds.contains(position) || distance < 0.5
        let mix: CGFloat = snap ? 1 : 1-exp(-dt*settings.follow)
        position.x += dx*mix
        position.y += dy*mix
        position.x = min(bounds.maxX-size/2,max(bounds.minX+size/2,position.x))
        position.y = min(bounds.maxY-size/2,max(bounds.minY+size/2,position.y))
        animationTime += dt*settings.speed
        let idle = now-activity
        let bed = settings.bedtime
        phase = 0
        jump = 0
        if let action, now-started < action.duration/settings.speed {
            pose = action
            phase = (now-started)*settings.speed/action.duration
            jump = sin(.pi*phase)
        } else {
            action = nil
            if idle >= bed { pose = .nap }
            else if idle >= bed-1.2 { pose = .yawn; phase = (idle-bed+1.2)/1.2 }
            else if idle >= min(1.5,bed*0.35) { pose = .sit }
            else if !snap && distance > 2 || moved && last != nil { pose = now < runningUntil ? .run : .walk }
            else { pose = .rest }
        }
        last = pointer
    }
}
func drawPal(_ pal: Pal, _ m: Motion, _ time: CGFloat, _ rect: CGRect) {
    layer(rect.minX,rect.minY,rect.width/120,rect.width/120) {
        pet(pal,m.pose,m.animationTime,m.jump,left:m.left,phase:m.phase)
    }
}
