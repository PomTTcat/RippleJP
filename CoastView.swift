import UIKit

final class CoastView: UIView {
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        context.saveGState()
        defer { context.restoreGState() }
        context.scaleBy(x: bounds.width / 320, y: bounds.height / 170)
        func fill(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            context.fill(CGRect(x: x, y: y, width: w, height: h))
        }
        let colors = [UIColor.systemBlue.cgColor, UIColor(red: 0.86, green: 0.95, blue: 1, alpha: 1).cgColor]
        if let sky = CGGradient(colorsSpace: nil, colors: colors as CFArray, locations: nil) {
            context.drawLinearGradient(sky, start: .zero, end: CGPoint(x: 0, y: 100), options: [])
        }
        UIColor.white.setFill()
        for i in 0..<28 {
            let r = CGFloat(7 + i * 13 % 15)
            context.fillEllipse(in: CGRect(x: CGFloat(i * 5 - 20), y: 67 - 2 * r, width: 2 * r, height: 2 * r))
        }
        UIColor(red: 1, green: 0.98, blue: 0.81, alpha: 1).setFill()
        context.fillEllipse(in: CGRect(x: 206, y: 27, width: 36, height: 36))
        UIColor(red: 0.25, green: 0.48, blue: 0.66, alpha: 1).setFill()
        context.move(to: CGPoint(x: 0, y: 100))
        for i in 0...32 {
            let y = 104 - abs(i - 21) - i * 13 % 8
            context.addLine(to: CGPoint(x: i * 10, y: y))
        }
        context.addLine(to: CGPoint(x: 320, y: 100))
        context.fillPath()
        UIColor(red: 0.04, green: 0.63, blue: 0.81, alpha: 1).setFill()
        fill(0, 98, 320, 72)
        UIColor.white.withAlphaComponent(0.74).setFill()
        for i in 0..<104 {
            let x = i < 55 ? i * 71 % 320 : 204 + i * 17 % 40
            fill(CGFloat(x), CGFloat(99 + i * 17 % 48), CGFloat(2 + i % 9), 1)
        }
        UIColor(red: 0.07, green: 0.16, blue: 0.26, alpha: 1).set()
        for i in 0..<3 {
            let x = CGFloat(42 + i * 128)
            let y = CGFloat(6 + i * 33)
            fill(x, y, CGFloat(5 - i), 170 - y)
            for a in [y + 8, y + 15] {
                fill(x - 12, a, 28, 2)
                context.move(to: CGPoint(x: x - 128, y: a - 33))
                context.addQuadCurve(to: CGPoint(x: x, y: a), control: CGPoint(x: x - 60, y: a + 9))
                context.strokePath()
            }
        }
        for i in 0..<12 { fill(CGFloat(i * 29), 136, 2, 28) }
        fill(0, 135, 320, 3)
        fill(0, 145, 320, 1)
        fill(0, 157, 320, 13)
    }
}
