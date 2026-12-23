// Draws the custom kitty icon: a cat winking with a terminal prompt, >_
// Light version of ../icon.swift.  Rebuild: swift wink-light.swift wink-light.icns
import AppKit
import SwiftUI

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func rgb(_ h: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [CGFloat(h >> 16 & 255) / 255, CGFloat(h >> 8 & 255) / 255, CGFloat(h & 255) / 255, a])!
}

func draw(_ px: Int) -> CGImage {
    let c = CGContext(data: nil, width: px, height: px, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let k = CGFloat(px) / 1024
    c.translateBy(x: 0, y: CGFloat(px)); c.scaleBy(x: k, y: -k)  // 1024 grid, y down

    func line(_ pts: [CGPoint], _ w: CGFloat, _ color: CGColor) {
        c.addLines(between: pts); c.setLineWidth(w); c.setLineCap(.round); c.setLineJoin(.round)
        c.setStrokeColor(color); c.strokePath()
    }
    func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

    // Tile: 824 px on a 1024 canvas, like Apple's own icons
    let tile = Path(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerRadius: 190, style: .continuous).cgPath
    c.saveGState()
    c.setShadow(offset: CGSize(width: 0, height: -10 * k), blur: 22 * k, color: rgb(0, 0.32))
    c.addPath(tile); c.setFillColor(rgb(0xf0f0f0)); c.fillPath(); c.restoreGState()
    c.saveGState(); c.addPath(tile); c.clip()
    c.drawLinearGradient(CGGradient(colorsSpace: cs, colors: [rgb(0xffffff), rgb(0xe6e7ea)] as CFArray, locations: [0, 1])!,
                         start: p(512, 100), end: p(512, 924), options: [])
    c.restoreGState()

    // Head
    let h = CGMutablePath()
    h.move(to: p(512, 736))
    h.addCurve(to: p(284, 540), control1: p(372, 736), control2: p(284, 664))
    h.addLine(to: p(284, 326)); h.addLine(to: p(418, 420)); h.addLine(to: p(606, 420)); h.addLine(to: p(740, 326)); h.addLine(to: p(740, 540))
    h.addCurve(to: p(512, 736), control1: p(740, 664), control2: p(652, 736)); h.closeSubpath()
    c.setFillColor(rgb(0x2b2d32)); c.setStrokeColor(rgb(0x2b2d32)); c.setLineWidth(56); c.setLineJoin(.round)
    c.addPath(h); c.drawPath(using: .fillStroke)

    // Eyes
    line([p(388, 512), p(452, 572), p(388, 632)], 52, rgb(0xf4f4f2))
    line([p(560, 632), p(648, 632)], 52, rgb(0x22c1c3))
    return c.makeImage()!
}

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "kitty.app.icns"
let set = NSTemporaryDirectory() + "kitty-\(getpid()).iconset"
try! FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
for s in [16, 32, 128, 256, 512] {
    for x in [1, 2] {
        let r = NSBitmapImageRep(cgImage: draw(s * x)); r.size = NSSize(width: s, height: s)
        try! r.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(set)/icon_\(s)x\(s)\(x == 2 ? "@2x" : "").png"))
    }
}
let t = Process(); t.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil"); t.arguments = ["-c", "icns", set, "-o", out]
try! t.run(); t.waitUntilExit(); try? FileManager.default.removeItem(atPath: set); exit(t.terminationStatus)
