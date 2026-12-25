import Cocoa

let pine = 0x213f38, muted = 0x58706a, green = 0x226651
let field = CGRect(x:24,y:96,width:412,height:188)
func box(_ r: CGRect,_ radius: CGFloat,_ fill: Int,_ border: Int? = nil) {
    paint(NSBezierPath(roundedRect:r,xRadius:radius,yRadius:radius),fill,border == nil ? 0 : 2,border ?? ink)
}
// AppKit renders on the main thread. Resolve each style once and keep a safe fallback.
private struct Style: Hashable {
    let size: CGFloat
    let weight: CGFloat
}
private var typefaces = [Style:NSFont]()
private func typeface(_ size:CGFloat, _ weight:NSFont.Weight) -> NSFont {
    let key = Style(size:size,weight:weight.rawValue)
    if let cached = typefaces[key] { return cached }
    let base = NSFont.systemFont(ofSize:size,weight:weight)
    let font = base.fontDescriptor.withDesign(.rounded).flatMap { NSFont(descriptor:$0,size:size) } ?? base
    typefaces[key] = font
    return font
}
func label(_ s:String,_ x:CGFloat,_ y:CGFloat,_ size:CGFloat,_ weight:NSFont.Weight = .medium,
           _ tint:Int = pine, center:Bool = false) {
    let font = typeface(size,weight)
    let a: [NSAttributedString.Key:Any] = [.font:font,.foregroundColor:color(tint)]
    let dx = center ? (s as NSString).size(withAttributes:a).width/2 : 0
    (s as NSString).draw(at:CGPoint(x:x-dx,y:y),withAttributes:a)
}
func card(_ i:Int) -> CGRect { CGRect(x:24+CGFloat(i)*140,y:334,width:132,height:119) }
func trickRect(_ i:Int) -> CGRect { CGRect(x:24+CGFloat(i%4)*105,y:338+CGFloat(i/4)*74,width:97,height:69) }
func tabRect(_ i:Int) -> CGRect { CGRect(x:24+CGFloat(i)*138,y:294,width:136,height:32) }
func scene(_ pal:Pal, _ m:Motion, _ time:CGFloat, _ size:CGFloat, _ paused:Bool, page:Int = 0, toy:Toy = Toy()) {
    box(CGRect(x:0,y:0,width:460,height:638),0,0xfffcf4)
    label("Pocket Pals",24,46,29,.heavy)
    box(CGRect(x:329,y:53,width:107,height:26),13,paused ? 0xeee9df : 0xe0f3e6)
    oval(345,66,4,4,paused ? muted : 0x318964)
    label(paused ? "Paused" : "On desktop",356,58,12,.bold,green)
    layer(24,96) {
        NSBezierPath(roundedRect:CGRect(origin:.zero,size:field.size),xRadius:19,yRadius:19).addClip()
        box(CGRect(origin:.zero,size:field.size),0,0xcdece7)
        oval(351,42,23,23,0xffdc82)
        for (x,y) in [(CGFloat(60),CGFloat(45)),(268,65)] {
            oval(x,y,32,8,0xfafef4); oval(x-6,y-6,13,11,0xfafef4); oval(x+9,y-4,10,8,0xfafef4)
        }
        oval(26,165,218,79,0xa3d5aa); oval(375,173,199,80,0x8ecaa4)
        oval(202,210,349,93,0xc5e69f)
        for (x,y) in [(35,145),(67,160),(313,145),(376,155),(89,131),(348,128)] {
            layer(CGFloat(x),CGFloat(y)) {
                curve([-3,0,-3,-2,-4,-4,-6,-5,0,-2,0,1,3,-6],nil,2.4,0x68ad73)
                if x%2==1 {
                    for i in 0...4 { oval(4*cos(CGFloat(i)*1.257),-8+4*sin(CGFloat(i)*1.257),3,3,0xffffec) }
                    oval(0,-8,2.8,2.8,0xffb845)
                }
            }
        }
        let w = size+40
        drawPal(pal,m,time,CGRect(x:m.position.x-w/2,y:field.height-m.position.y-w/2,width:w,height:w))
        toy.draw()
        let hint = toy.held ? "Let go to toss!" : toy.thrown ? "Catch it, \(pal.name)!" : "Drag the ball  ·  Click, scroll or wiggle"
        label(paused ? "Resume to play" : hint,206,163,12,.bold,pine,center:true)
        let status = paused ? "Paused" : m.pose.rawValue
        box(CGRect(x:10,y:10,width:78,height:22),11,0xfffcf4)
        label(status,49,13,12,.bold,green,center:true)
    }
    box(CGRect(x:24,y:294,width:412,height:32),12,0xf0eee4)
    for (index,title) in ["Pals","Tricks","Settings"].enumerated() {
        let r = tabRect(index)
        if page == index { box(r,12,green) }
        label(title,r.midX,301,14,.bold,page == index ? 0xffffff : muted,center:true)
    }
    if page == 1 {
        for (i,trick) in Pose.tricks.enumerated() {
            let rect = trickRect(i)
            let active = trick == m.pose
            box(rect,12,active ? 0xe2f4e4 : 0xf5f1e7,active ? green : nil)
            layer(rect.midX-24,rect.minY,0.4,0.4) { pet(pal,trick,1.3,1,phase:0.48) }
            label(trick.rawValue,rect.midX,rect.minY+48,12,.bold,pine,center:true)
        }
    } else if page == 2 {
        for (i,title) in ["Fall asleep after","Follow speed","Click reaction","Animation speed","Scroll & shake"].enumerated() {
            let y = CGFloat(i)*44+346
            label(title,25,y,15,.semibold)
            if i < 4 { box(CGRect(x:24,y:y+31,width:412,height:1),0,0xeeeae1) }
        }
    } else {
    for p in Pal.allCases {
        let r = card(p.rawValue), selected = p == pal
        box(r,15,selected ? 0xe8f5e8 : 0xf5f1e7,selected ? green : nil)
        layer(r.midX-37,r.minY+1,0.61,0.61) { pet(p,.rest,1) }
        if selected {
            oval(r.maxX-15,r.minY+15,8,8,green)
            label("✓",r.maxX-15,r.minY+8,11,.heavy,0xffffff,center:true)
        }
        label(p.name,r.midX,407,15,.bold,pine,center:true)
        label(p.kind,r.midX,426,12,.medium,muted,center:true)
    }
    label("Size",25,477,16,.bold)
    label("\(Int(size)) pt",405,479,13,.semibold,muted,center:true)
    label("Animal sounds",25,523,16,.bold)
    }
    box(CGRect(x:24,y:564,width:412,height:1),0,0xe4e4d9)
    box(CGRect(x:24,y:581,width:297,height:39),12,green)
    label(paused ? "Resume" : "Pause",172,590,16,.bold,0xffffff,center:true)
    box(CGRect(x:332,y:581,width:104,height:39),12,0xeeeae1)
    label("Quit",384,590,16,.bold,pine,center:true)
}
