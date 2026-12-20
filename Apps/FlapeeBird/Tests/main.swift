import Foundation
for (w,h): (CGFloat,CGFloat) in [(414,736),(390,844),(393,852),(375,667),(320,568),(768,1024)] {
    let map = WorldMap(size: CGSize(width:w,height:h))
    precondition(map.world(CGPoint(x:w/2,y:h/2)) == .zero)
    for x in 0...20 {
        for y in 0...20 {
            let p = CGPoint(x:CGFloat(x)*w/20,y:CGFloat(y)*h/20)
            let q = map.world(p)
            let back = map.screen(q)
            precondition(hypot(back.x-p.x,back.y-p.y) < 1e-9)
            precondition(abs(q.x - (CGFloat(x)-10)/20) < 1e-9)
            precondition(abs(q.y - (10-CGFloat(y))*h/(20*w)) < 1e-9)
        }
    }
    print(w,h,"passed")
}
