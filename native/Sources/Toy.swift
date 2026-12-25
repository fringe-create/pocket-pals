import Cocoa

struct Toy {
    var point = CGPoint(x:348,y:132)
    var velocity = CGPoint.zero
    var held = false
    var thrown = false
    var angle:CGFloat = 0
    var lastTime:CGFloat = 0
    mutating func drag(_ p:CGPoint, _ time:CGFloat) {
        let dt = max(0.016,time-lastTime)
        let target = CGPoint(x:min(394,max(18,p.x)),y:min(141,max(17,p.y)))
        let dx = target.x-point.x
        velocity = CGPoint(x:min(540,max(-540,dx/dt)),y:min(320,max(-320,(target.y-point.y)/dt)))
        angle += dx/14
        point = target
        lastTime = time
        held = true
        thrown = false
    }
    mutating func release(_ time:CGFloat) {
        held = false
        thrown = true
        if time-lastTime > 0.09 { velocity = .zero }
        if abs(velocity.x)<60 { velocity.x = point.x > 206 ? -235 : 235 }
        velocity.y = min(-140,velocity.y)
    }
    mutating func advance(_ delta:CGFloat) -> Bool {
        guard thrown else { return false }
        let dt = min(delta,0.05)
        velocity.y += 920*dt
        point.x += velocity.x*dt
        point.y += velocity.y*dt
        angle += velocity.x*dt/14
        if point.x<18 || point.x>394 { velocity.x *= -0.65; point.x = min(394,max(18,point.x)) }
        if point.y<16 { point.y = 16; velocity.y = abs(velocity.y) }
        if point.y>=141 {
            point.y = 141
            velocity.x *= 0.72
            velocity.y *= -0.52
            if abs(velocity.y)<30 { thrown = false; return true }
        }
        return false
    }
    func draw() {
        layer(point.x,point.y,1,1,angle) {
            oval(0,0,15,15,0xfff9e9)
            oval(0,0,13,13,0xfa7057)
            curve([-10,-7,-6,-6,6,-6,10,-7],nil,3,0xffdf83)
            curve([-10,7,-6,6,6,6,10,7],nil,3,0xffdf83)
            oval(-5,-3,3,2,0xffc4a1)
        }
    }
}
