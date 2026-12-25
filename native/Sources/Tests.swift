import Cocoa
func runTests() {
    behaviorTests()
    var m = Motion()
    let a = CGRect(x:0,y:0,width:1440,height:900)
    let b = CGRect(x:-1920,y:-140,width:1920,height:1080)
    func tick(_ x:CGFloat,_ y:CGFloat,_ t:CGFloat,_ click:Bool = false) {
        let bounds = x < 0 ? b : a
        m.tick(pointer:CGPoint(x:x,y:y),bounds:bounds,size:100,now:t,dt:1/60,reaction:click ? .leap : nil)
        precondition(bounds.contains(CGRect(x:m.position.x-50,y:m.position.y-50,width:100,height:100)))
    }
    tick(600,400,1)
    precondition(m.pose == .rest)
    tick(900,400,2)
    precondition(m.pose == .run)
    tick(900,400,3,true)
    tick(900,400,3.23)
    precondition(m.pose == .leap && m.jump > 0.99)
    for i in 1...500 { tick(900,400,3.23+CGFloat(i)/60) }
    precondition(m.pose == .nap)
    tick(898,400,12)
    precondition(m.left && m.pose == .stretch)
    tick(-1,-139,13)
    tick(-1920,939,14)
    tick(1439,899,15)
    tick(0,0,16)
    let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:920,pixelsHigh:638,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    let context = NSGraphicsContext(bitmapImageRep:rep)!
    NSGraphicsContext.current = NSGraphicsContext(cgContext:context.cgContext,flipped:true)
    layer(0,638,1,-1) {
        m.position = CGPoint(x:206,y:94)
        m.pose = .rest
        m.left = false
        scene(.dog,m,1,76,false)
        box(CGRect(x:460,y:0,width:460,height:638),0,0xffffff)
        for p in Pal.allCases {
            for (i,pose) in [Pose.rest,.walk,.leap,.nap].enumerated() {
                layer(466+CGFloat(p.rawValue)*150,20+CGFloat(i)*150,1.22,1.22) {
                    pet(p,pose,1,pose == .leap ? 1 : 0,left:pose == .walk)
                }
            }
        }
    }
    NSGraphicsContext.current = nil
    try! rep.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:".build/preview.png"))
    proofs()
    print("Motion, display bounds and drawing tests passed")
}

func behaviorTests() {
    var m = Motion()
    var config = Behavior()
    func check(_ t:CGFloat,_ expected:Pose,_ x:CGFloat = 210) {
        m.tick(pointer:CGPoint(x:x,y:120),bounds:CGRect(x:0,y:0,width:500,height:350),
               size:76,now:t,dt:1/60,settings:config)
        precondition(m.pose == expected,"Unexpected pose at \(t): \(m.pose)")
    }
    check(1,.rest)
    check(3,.sit)
    check(5,.yawn,211)
    check(6,.nap)
    check(100,.nap,209)
    check(101,.stretch,218)
    check(103,.sit,218)
    config.bedtime = .infinity
    check(200,.sit,218)
    var g = Gestures()
    let actions = (0...6).compactMap { i in g.shake(x:i%2 == 0 ? 50 : 110,time:CGFloat(i)*0.08) }
    precondition(actions == [.wiggle,.roll])
    var toy = Toy()
    toy.drag(CGPoint(x:320,y:80),1)
    toy.release(1.3)
    var caught = 0
    for _ in 0..<240 {
        if toy.advance(1/60) { caught += 1 }
        precondition((18...394).contains(toy.point.x) && (16...141).contains(toy.point.y))
    }
    precondition(caught == 1 && !toy.thrown)
    print("Bedtime, jitter, wake, shake and toss tests passed")
}
