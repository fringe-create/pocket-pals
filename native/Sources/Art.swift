import Cocoa

enum Pal: Int, CaseIterable {
    case dog, dino, cat
    var name: String { ["Sophie", "Pip", "Marmalade"][rawValue] }
    var kind: String { ["Beagle", "Dinosaur", "Ginger cat"][rawValue] }
}
let ink = 0x392931, cream = 0xfff5dd, blush = 0xff9383
func color(_ n: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(n >> 16)/255, green: CGFloat(n >> 8 & 255)/255,
            blue: CGFloat(n & 255)/255, alpha: alpha)
}
func layer(_ x: CGFloat, _ y: CGFloat, _ sx: CGFloat = 1, _ sy: CGFloat = 1,
           _ angle: CGFloat = 0, draw: () -> Void) {
    guard let c = NSGraphicsContext.current?.cgContext else { return }
    NSGraphicsContext.saveGraphicsState()
    c.translateBy(x: x, y: y)
    c.rotate(by: angle)
    c.scaleBy(x: sx, y: sy)
    draw()
    NSGraphicsContext.restoreGraphicsState()
}
func paint(_ p: NSBezierPath, _ fill: Int?, _ w: CGFloat, _ stroke: Int = ink) {
    if edging {
        color(0xfffdf7).setStroke()
        p.lineWidth = w + 7
        p.lineCapStyle = .round
        p.lineJoinStyle = .round
        p.stroke()
        return
    }
    if let fill { color(fill).setFill(); p.fill() }
    if w > 0 {
        color(stroke).setStroke()
        p.lineWidth = w
        p.lineCapStyle = .round
        p.lineJoinStyle = .round
        p.stroke()
    }
}
func oval(_ x: CGFloat,_ y: CGFloat,_ rx: CGFloat,_ ry: CGFloat,_ fill: Int,_ w: CGFloat = 0) {
    paint(NSBezierPath(ovalIn: CGRect(x:x-rx,y:y-ry,width:rx*2,height:ry*2)),fill,w)
}
// Each six coordinates after the starting point describe a cubic segment.
func curve(_ a: [CGFloat], _ fill: Int? = nil, _ w: CGFloat = 3, _ stroke: Int = ink) {
    let p = NSBezierPath()
    p.move(to: CGPoint(x:a[0],y:a[1]))
    for i in stride(from:2,to:a.count,by:6) {
        p.curve(to: CGPoint(x:a[i+4],y:a[i+5]), controlPoint1: CGPoint(x:a[i],y:a[i+1]),
                controlPoint2: CGPoint(x:a[i+2],y:a[i+3]))
    }
    if fill != nil { p.close() }
    paint(p,fill,w,stroke)
}

// All drawing happens on the main thread. Stroke the silhouette beneath the color pass.
private var edging = false
private let cocoa = 0x291b21, milk = 0xfff6df, toast = 0xde8944
private let ear = 0x61362a, orange = 0xfa9c40, stripe = 0xc45727
private let jade = 0x50c4a4, berry = 0xd64e62, mango = 0xffbd40

private func shape(_ a:[CGFloat], _ fill:Int) { curve(a,fill,0) }

private struct Sprite {
    let pal:Pal
    let pose:Pose
    let t, jump:CGFloat
    var pup:Bool { pal == .dog }
    var bird:Bool { pal == .dino }
    var sleep:Bool { pose == .nap || pose == .yawn || pose == .stretch }
    var happy:Bool { pose == .leap || pose == .wiggle || pose == .roll || pose == .speak }
    var moving:Bool { pose == .walk || pose == .run }
    var step:CGFloat { pose == .run ? sin(t*18) : moving ? sin(t*10) : 0 }
    var breath:CGFloat { sin(t*2.6) }
    var fur:Int { pup ? toast : bird ? jade : orange }

    func face() {
        // Head coordinates are relative to the middle of the face.
        if pup {
            oval(0,0,33,29,toast)
            oval(0,9,34,22,toast)
            shape([-4,-28,3,-31,9,-27,6,-19,3,-8,6,1,17,9,32,23,15,31,0,31,-19,31,-30,20,-16,9,-4,0,-3,-11,-4,-28],milk)
            for s:CGFloat in [-1,1] {
                layer(s*25,-17,s,1,-s*(0.09*step+0.63*jump)) {
                    shape([-3,-4,9,-6,21,13,19,30,17,46,-1,44,-2,33,-3,23,5,7,-3,-4],ear)
                    shape([3,0,12,4,19,19,16,26,14,14,8,6,3,0],0x915033)
                }
                layer(s*16,-8,1,1,s*0.16) { oval(0,0,4.6,2.4,milk) }
            }
        } else if bird {
            // Swept feathers, round cheeks and a little tooth.
            shape([-21,-16,-44,-38,-24,-39,-12,-30,-18,-50,2,-44,7,-23],berry)
            shape([-26,-8,-41,-24,-30,-29,-14,-21,-18,-37,-5,-36,3,-23],jade)
            shape([-36,2,-36,-36,31,-39,33,-1,46,26,18,30,1,30,-24,30,-43,21,-36,2],jade)
            for s:CGFloat in [-1,1] {
                oval(21*s,-11,3,2.3,0x248978)
                oval(15*s,-15,2,1.6,0x248978)
            }
        } else {
            shape([-35,3,-36,-12,-31,-42,-25,-40,-21,-40,-12,-28,-8,-25,-2,-26,4,-26,10,-25,17,-33,25,-42,28,-39,33,-34,36,-10,35,3,41,36,-42,37,-35,3],orange)
            for s:CGFloat in [-1,1] {
                layer(0,0,s,1) {
                    shape([17,-23,20,-26,24,-33,26,-32,28,-30,29,-21,29,-15],0xffcb9c)
                    shape([8,-22,14,-20,13,-12,10,-8,8,-12,7,-16,8,-22],stripe)
                    shape([35,4,30,5,28,6,27,8,31,8,34,8,35,7],stripe)
                    shape([34,11,30,11,28,12,27,13,29,14,32,15,33,14],stripe)
                }
            }
            shape([-3,-25,-4,-17,-3,-10,0,-7,4,-13,4,-21,3,-25],stripe)
            shape([-22,23,-12,23,-10,10,0,10,10,10,12,23,22,23,13,30,-13,30,-22,23],milk)
        }
        if edging { return }
        let look:CGFloat = moving ? 4 : 1.2+sin(t*1.8)
        for s:CGFloat in [-1,1] {
            layer(s*(bird ? 19 : 16)+look,6) {
                if sleep || happy || t.truncatingRemainder(dividingBy:3.65)<0.105 {
                    let k:CGFloat = happy ? -7 : 5
                    curve([-6,0,-4,k,4,k,6,0],nil,3,cocoa)
                } else {
                    oval(0,0,10.1,10.6,milk)
                    oval(look*0.32-s*0.65,0.45,7.6,8.2,cocoa)
                    oval(-1.6,-2.8,1.5,1.5,0xffffff)
                }
                oval(s*4,11.8,3.6,1.8,bird ? 0xff9e85 : 0xf08057)
            }
        }
        layer(look,0) {
            if happy {
                oval(0,19,5,6,cocoa)
                oval(0,22,4,3.5,0xff6478)
            }
            if bird {
                shape([-15,17,-15,8,17,7,18,16,21,30,-17,32,-15,17],0xffdf9c)
                for side:CGFloat in [-1,1] {
                    oval(5*side,15,1.6,2,0x884a32)
                    layer(side*9,21,side,1) { shape([-3,0,0,10,3,5,3,-1],0xffffff) }
                }
                if happy { oval(0,22,6,4,cocoa); oval(0,24,4,2,0xfa7788) }
                curve([-12,20,-4,23,4,23,13,19],nil,1.7,0x984534)
            } else if pup {
                shape([-6,12,-6,8,6,8,6,12,6,16,0,18,0,18,0,18,-6,16,-6,12],cocoa)
                if !happy { curve([-5,19,-3,21,0,20,0,17,0,20,3,21,5,19],nil,1.65,cocoa) }
            } else {
                shape([-3,13,-3,11,3,11,3,13,3,17,-3,17,-3,13],0x9c4335)
                if !happy { curve([-5,17,-4,20,-1,20,0,16,1,20,4,20,5,17],nil,1.8,cocoa) }
            }
        }
    }

    func standing() {
        let bob = abs(step)*(pose == .run ? 7 : 3) + breath*1.25
        let shift:CGFloat = moving ? 8 : 0
        let wag = sin(t*(pup ? 10 : 3.8))
        let body = pup ? 0x52332d : bird ? 0x279f86 : orange
        layer(58-shift,74-bob) {
            if bird {
                layer(-12,5,0.84,1,wag*0.11) {
                    shape([-30,-5,-43,-28,-29,-27,-22,-11,-25,-27,-10,-22,-11,-3],berry)
                    shape([9,15,-21,23,-36,0,-39,-17,-21,1,-14,-13,9,-7],jade)
                }
            } else {
                layer(pup ? -16 : -12,2,moving ? 0.82 : 1.08,pup ? 0.84 : 1.34,wag*0.13) {
                    let path:[CGFloat] = [-1,2,-25,7,-27,-25,-21,-36]
                    curve(path,nil,pup ? 11 : 13,pup ? toast : orange)
                    if !pup {
                        for i:CGFloat in [0,1,2] {
                            layer(-23+i, -23+9*i,1,1,-i*0.2) { oval(0,0,6.2,2.5,stripe) }
                        }
                    }
                    curve([-23,-31,-23,-33,-22,-35,-21,-36],nil,pup ? 11 : 13,milk)
                }
            }
            oval(0,2,25+shift,pup ? 15 : 20,body)
            if moving && !bird {
                for s:CGFloat in [-1,1] {
                    let rear = -16+s*7
                    let reach = rear-step*s*9
                    let y = 23+min(0,-step*s)*11+bob
                    curve([rear,2,rear,8,reach,y-6,reach,y],nil,14,pup ? toast : 0xe58132)
                    oval(reach,y,7,7,0xf2d6b3)
                }
            }
            for s:CGFloat in [-1,1] {
                let stride = step*s
                let y = 26+min(0,stride)*12+bob
                let x = s*12+shift*2.1+s*jump*7
                if bird {
                    curve([x,7,x,15,x+stride*8,y,x+stride*8+5,y],nil,14,mango)
                } else {
                    curve([x,-1,x,6,x+stride*6,y-5,x+stride*6,y],nil,17,pup ? milk : orange)
                    oval(x+stride*6,y,8.55,8.55,milk)
                }
            }
            oval(shift*1.7,2,18,16,pup ? milk : bird ? 0xffda94 : milk)
            if pup {
                curve([-17+shift,-5,-9+shift,1,11+shift,3,23+shift,-5],nil,7,0xe4473f)
                oval(5+shift,1,4,5,mango)
            }
            if bird && !happy {
                for s:CGFloat in [-1,1] {
                    layer(shift*1.7+s*19,0,s,1,s*step*0.3) {
                        curve([0,-5,8,2,5,9,1,10],nil,11,jade)
                    }
                }
            }
        }
        layer(61+shift,44-bob,1,1,step*0.06+breath*0.08) { face() }
        if pose == .leap {
            for side:CGFloat in [-1,1] {
                layer(59+side*(16+13*jump),84-17*jump,side,1,side*jump*0.32) {
                    let paw = bird ? jade : milk
                    curve([0,1,0,7,-2,9,-5,10],nil,15,paw)
                    oval(0,0,10,10,paw)
                    oval(0,2,4.5,3.7,0xf07e79)
                    for i:CGFloat in [-1,0,1] { oval(i*5,-5+abs(i)*2,1.8,2,0xf07e79) }
                }
            }
        }
    }

    func paw(_ side:CGFloat, _ lift:CGFloat) {
        let color = bird ? jade : milk
        let x = 60+side*(17+lift*19), y = 95-lift*42
        curve([60+side*15,78,x,93,x,y+9,x,y],nil,15,color)
        layer(x,y,side,1,side*lift*0.42) {
            oval(0,0,12,12,color)
            oval(0,3,5,4,0xe77776)
            for i:CGFloat in [-1,0,1] { oval(i*5,-5+abs(i)*2,2,2.4,0xf68980) }
        }
    }

    func seated(_ drop:CGFloat) {
        let coat = pup ? 0x52332d : bird ? jade : orange
        let wag = sin(t*4)*5
        curve([43,91,17,108,7,83,14,69+wag],nil,14,fur)
        oval(14,69+wag,7,7,bird ? berry : milk)
        oval(60,84,34,20,coat)
        oval(60,84,20,20,bird ? 0xffdca4 : milk)
        for side:CGFloat in [-1,1] { oval(60+side*14,100,11,7,bird ? mango : milk) }
        layer(60+drop*9,53+drop*21+breath*1.7,1-drop*0.1,1-drop*0.19,0.12*breath) {
            face()
            if pose == .yawn {
                oval(0,21,5,3+5*sin(drop * .pi),cocoa)
                oval(0,23,3,2,0xfa8088)
            }
        }
        if pose == .wait {
            for n in 0...2 {
                let a = t*5+CGFloat(n)*2.094
                oval(99+9*cos(a),17+9*sin(a),3.6,3.6,[mango,berry,jade][n])
            }
        }
    }

    func bow(_ amount:CGFloat) {
        let y = 46+amount*25
        curve([36,69,14,69,14,47,20,40+breath*5],nil,12,fur)
        oval(20,40+breath*5,6,6,milk)
        oval(40,72,27,23,pup ? ear : fur)
        oval(31,94,11,10,bird ? mango : milk)
        for i:CGFloat in [-1,1] {
            let end = 68+i*15+amount*16
            curve([51+i*13,74,52+i*14,91,end-10,101,end,101],nil,14,bird ? mango : milk)
        }
        layer(63+amount*7,y,0.91,0.92,amount*0.11) { face() }
    }

    func curled() {
        layer(0,breath*1.4) {
            oval(48,77,39,25,pup ? 0x422e2a : fur)
            if !pup {
                for i:CGFloat in [0,1,2] {
                    layer(24+10*i,64-i*2,1,1,0.42-i*0.18) { oval(0,0,3,7,bird ? berry : stripe) }
                }
            }
            layer(75,76,0.86,0.82,0.08) { face() }
        }
        curve([18,81,19,99,40,98,59,98],nil,15,pup ? toast : fur)
        curve([49,98,52,98,56,98,59,98],nil,15,milk)
        oval(86,100,10,5,bird ? mango : milk)
    }
}

func pet(_ pal:Pal,_ pose:Pose,_ t:CGFloat,_ jump:CGFloat = 0,left:Bool = false,phase:CGFloat = 0) {
    let lift = pose == .leap ? jump : pose == .run ? abs(sin(t*18))*0.28 : 0
    let sprite = Sprite(pal:pal,pose:pose,t:t,jump:lift)
    let pulse = sin(.pi*phase)
    for i in 0...6 {
        color(0x39232d,0.032).setFill()
        NSBezierPath(ovalIn:CGRect(x:17+i*3,y:101+i,width:86-i*6,height:16-i*2)).fill()
    }
    layer(left ? 120 : 0,0,left ? -1 : 1,1) {
        for outline in [true,false] {
            edging = outline
            switch pose {
            case .nap:
                sprite.curled()
                for n:CGFloat in [0,1] {
                    let rise = (t*0.55+n*0.5).truncatingRemainder(dividingBy:1)
                    let scale = 0.35+sin(rise * .pi)
                    layer(20+22*rise,42-32*rise,scale,scale,-0.2) {
                        curve([0,0,2,0,7,0,9,0,7,2,2,8,0,10,3,10,6,10,9,10],nil,3,cocoa)
                    }
                }
            case .sit,.wait,.yawn:
                layer(6,8,0.9,0.92) { sprite.seated(pose == .yawn ? phase : 0) }
            case .stretch,.pounce:
                let reach = pose == .stretch ? (1-phase*phase) : pulse
                layer(4,8,0.93,0.92) { sprite.bow(reach) }
            case .roll:
                let angle = (phase*phase*(3-2*phase))*2*CGFloat.pi
                layer(60,62+3*pulse,0.71,0.71,angle) {
                    layer(-60,-60) {
                        sprite.standing()
                        sprite.paw(-1,0.56)
                        sprite.paw(1,0.56)
                    }
                }
            default:
                let tilt = pose == .wiggle ? pulse*sin(phase*8 * .pi)*0.21 : 0
                let pop = pose == .speak ? 0.73 : 0.9
                let height = pose == .speak ? 0.68 : 0.88-lift*0.055
                layer(60,63-6*lift,pop,height,tilt) {
                    layer(-60,pose == .speak ? -43 : -58) {
                        sprite.standing()
                        if pose == .wave || pose == .highFive {
                            sprite.paw((pose == .wave) != left ? -1 : 1,pulse)
                        }
                    }
                }
                if pose == .leap {
                    layer(16,23-10*jump,0.95,0.95,-0.19) {
                        shape([0,9,-22,-5,-6,-14,0,-6,7,-14,20,-4,0,9],0xff4266)
                    }
                }
            }
        }
    }
    if pose == .speak {
        let phrase = ["Woof!","Rawr!","Mew!"][pal.rawValue]
        layer(60,17+2*sin(phase*12),0.85+0.15*pulse,0.85+0.15*pulse) {
            box(CGRect(x:-35,y:-13,width:70,height:26),13,0xfffdf7)
            shape([-3,12,6,22,7,21,9,11],0xfffdf7)
            label(phrase,0,-11,17,.heavy,cocoa,center:true)
        }
    }
}
