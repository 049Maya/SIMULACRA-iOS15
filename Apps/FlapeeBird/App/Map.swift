import CoreGraphics

// UIKit points, positive down. World units, positive up.
struct WorldMap {
    let size: CGSize
    func world(_ p: CGPoint) -> CGPoint {
        CGPoint(x: p.x / size.width - 0.5, y: (size.height / 2 - p.y) / size.width)
    }
    func screen(_ p: CGPoint) -> CGPoint {
        CGPoint(x: (p.x + 0.5) * size.width, y: size.height / 2 - p.y * size.width)
    }
}
