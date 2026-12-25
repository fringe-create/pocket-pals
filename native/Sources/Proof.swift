import Cocoa
import ImageIO

private func render(_ width:Int,_ height:Int,_ body:()->Void) -> CGImage {
    let rep = NSBitmapImageRep(bitmapDataPlanes:nil,pixelsWide:width,pixelsHigh:height,bitsPerSample:8,samplesPerPixel:4,hasAlpha:true,isPlanar:false,colorSpaceName:.deviceRGB,bytesPerRow:0,bitsPerPixel:0)!
    let ctx = NSGraphicsContext(bitmapImageRep:rep)!
    NSGraphicsContext.current = NSGraphicsContext(cgContext:ctx.cgContext,flipped:true)
    layer(0,CGFloat(height),1,-1,draw:body)
    NSGraphicsContext.current = nil
    return rep.cgImage!
}

func proofs() {
    for pal in Pal.allCases {
        for pose in Pose.allCases {
            for n in 0..<40 {
                let frame = render(124,124) {
                    layer(2,2) { pet(pal,pose,CGFloat(n)/10,pose == .leap ? sin(CGFloat(n)/40 * .pi) : 0,phase:CGFloat(n)/40) }
                }
                let rep = NSBitmapImageRep(cgImage:frame)
                var clipped = false
                for edge in [1,122] {
                    for i in 0..<124 {
                        if rep.colorAt(x:i,y:edge)!.alphaComponent > 0.05 || rep.colorAt(x:edge,y:i)!.alphaComponent > 0.05 { clipped = true }
                    }
                }
                precondition(!clipped,"Clipping \(pal) \(pose) \(n)")
            }
        }
    }
    let sequence:[Pose] = [.walk,.run,.wave,.highFive,.leap,.wiggle,.roll,.speak,.pounce,.wait,.sit,.yawn,.nap,.nap,.stretch]
    let destination = URL(fileURLWithPath:".build/Playtime.gif")
    let gif = CGImageDestinationCreateWithURL(destination as CFURL,"com.compuserve.gif" as CFString,sequence.count*18,nil)!
    CGImageDestinationSetProperties(gif,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFLoopCount:0]] as CFDictionary)
    for frame in 0..<(sequence.count*18) {
        autoreleasepool {
            let shot = render(480,214) {
                box(CGRect(x:0,y:0,width:480,height:214),0,0xe3f1e7)
                let t = CGFloat(frame)/18
                let pose = sequence[frame/18]
                let phase = CGFloat(frame%18)/18
                box(CGRect(x:182,y:12,width:116,height:27),13,green)
                label(pose.rawValue,240,17,14,.bold,0xffffff,center:true)
                for pal in Pal.allCases {
                    let x = 80+160*CGFloat(pal.rawValue)
                    let offset = pose == .walk || pose == .run ? -21*sin(.pi*2*phase) : 0
                    layer(x-60+offset,44) { pet(pal,pose,t+1,sin(.pi*phase),left:offset != 0 && cos(.pi*2*phase)>0,phase:phase) }
                    label(pal.name,x,174,16,.bold,pine,center:true)
                }
            }
            CGImageDestinationAddImage(gif,shot,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime:0.06]] as CFDictionary)
        }
    }
    precondition(CGImageDestinationFinalize(gif))
    print("Checked 1800 sprite frames for clipping")
    let proof = render(570,370) {
        box(CGRect(x:0,y:0,width:570,height:370),0,0xe4e9e7)
        box(CGRect(x:0,y:226,width:570,height:144),0,0x303a46)
        for p in Pal.allCases {
            let x = 95+190*CGFloat(p.rawValue)
            layer(x-62,12,124/120,124/120) { pet(p,.rest,1) }
            label(p.name,x,143,17,.bold,pine,center:true)
            for (i,pose) in [Pose.rest,.walk,.leap,.nap].enumerated() {
                layer(x-90+CGFloat(i)*46,174,1/3,1/3) { pet(p,pose,1.4,pose == .leap ? 1 : 0) }
            }
            for (i,pose) in [Pose.rest,.walk,.leap,.nap].enumerated() {
                layer(x-80+CGFloat(i%2)*83,226+CGFloat(i/2)*68,76/120,76/120) { pet(p,pose,1.4,pose == .leap ? 1 : 0) }
            }
        }
    }
    try! NSBitmapImageRep(cgImage:proof).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:".build/Pals-at-size.png"))
}

func stressTest() {
    var m = Motion()
    m.position = CGPoint(x:206,y:103)
    for batch in 0..<300 {
        autoreleasepool {
            _ = render(115,160) {
                layer(0,0,0.25,0.25) {
                    for frame in 0..<60 {
                        m.pose = Pose.allCases[(frame+batch)%Pose.allCases.count]
                        m.phase = CGFloat(frame)/60
                        m.animationTime += 1/60
                        m.jump = sin(m.phase * .pi)
                        scene(Pal.allCases[batch%3],m,m.animationTime,76,false,page:frame%3)
                    }
                }
            }
        }
    }
    print("18,000 offscreen playground redraws passed")
}
