// Draws the Ghostty icons: Ghostty.icns, the variants and the strip of the README.
// Rebuild:  cd ~/dotfiles_macos/ghostty/icon && swift icons.swift
import AppKit
import SwiftUI

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func rgb(_ h: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [CGFloat(h >> 16 & 255) / 255, CGFloat(h >> 8 & 255) / 255, CGFloat(h & 255) / 255, a])!
}
func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }
let white: UInt32 = 0xf4f4f2, dark: UInt32 = 0x2b2d32, teal: UInt32 = 0x22c1c3, deepTeal: UInt32 = 0x0fa3a8

/// One icon on a grid of 1024, y down. `k` is the number of pixels per grid unit.
struct Pen {
    let c: CGContext, k: CGFloat

    func stroke(_ path: CGPath, _ width: CGFloat, _ color: UInt32) {
        c.addPath(path); c.setLineWidth(width); c.setStrokeColor(rgb(color)); c.strokePath()
    }
    func line(_ points: [CGPoint], _ width: CGFloat, _ color: UInt32) {
        let path = CGMutablePath(); path.addLines(between: points); stroke(path, width, color)
    }
    /// A filled shape whose corners are rounded by a line around it
    func solid(_ path: CGPath, _ width: CGFloat, _ color: UInt32) {
        c.addPath(path); c.setLineWidth(width); c.setFillColor(rgb(color)); c.setStrokeColor(rgb(color)); c.drawPath(using: .fillStroke)
    }
    /// The tile has 824 of the 1024 units, like the icons of Apple.
    func tile(light: Bool = false) {
        if light {  // a white tile looks larger than a dark one of the same size
            c.translateBy(x: 512 * 0.03, y: 512 * 0.03); c.scaleBy(x: 0.97, y: 0.97)
        }
        let (top, bottom): (UInt32, UInt32) = light ? (0xffffff, 0xe6e7ea) : (0x3a3d44, 0x222428)
        let shape = Path(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerRadius: 212, style: .continuous).cgPath
        c.saveGState()
        c.setShadow(offset: CGSize(width: 0, height: -10 * k), blur: 22 * k, color: rgb(0, 0.32))
        c.addPath(shape); c.setFillColor(rgb(bottom)); c.fillPath(); c.restoreGState()
        c.saveGState(); c.addPath(shape); c.clip()
        c.drawLinearGradient(CGGradient(colorsSpace: cs, colors: [rgb(top), rgb(bottom)] as CFArray, locations: [0, 1])!,
                             start: p(512, 100), end: p(512, 924), options: [])
        c.restoreGState()
    }
}

/// Draw icons side by side, each `size` pixels wide.
func picture(_ icons: [(Pen) -> Void], _ size: Int) -> NSBitmapImageRep {
    let c = CGContext(data: nil, width: size * icons.count, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let k = CGFloat(size) / 1024
    c.translateBy(x: 0, y: CGFloat(size)); c.scaleBy(x: k, y: -k)
    c.setLineCap(.round); c.setLineJoin(.round)
    for icon in icons {
        c.saveGState(); icon(Pen(c: c, k: k)); c.restoreGState()
        c.translateBy(x: 1024, y: 0)
    }
    return NSBitmapImageRep(cgImage: c.makeImage()!)
}
func save(_ picture: NSBitmapImageRep, _ path: String) {
    try! picture.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

func icns(_ icon: @escaping (Pen) -> Void, _ path: String) {
    let set = NSTemporaryDirectory() + "ghostty-\(getpid()).iconset"
    try! FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
    for s in [16, 32, 128, 256, 512] {
        for x in [1, 2] {
            let r = picture([icon], s * x); r.size = NSSize(width: s, height: s)
            save(r, "\(set)/icon_\(s)x\(s)\(x == 2 ? "@2x" : "").png")
        }
    }
    let t = Process(); t.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil"); t.arguments = ["-c", "icns", set, "-o", path]
    try! t.run(); t.waitUntilExit(); try? FileManager.default.removeItem(atPath: set)
}

/// A ghost between x = l and r: a round top at y = t and a hem of three waves at y = b.
func ghost(_ l: CGFloat, _ r: CGFloat, _ t: CGFloat, _ b: CGFloat) -> CGPath {
    let h = CGMutablePath(), radius = (r - l) / 2, wave = (r - l) / 6, depth = wave * 0.95
    h.move(to: p(l, b))
    h.addLine(to: p(l, t + radius))
    h.addArc(center: p(l + radius, t + radius), radius: radius, startAngle: .pi, endAngle: 0, clockwise: false)
    h.addLine(to: p(r, b))
    for i in 0..<3 {
        let x = r - CGFloat(i) * 2 * wave
        h.addLine(to: p(x - wave, b - depth))
        h.addLine(to: p(x - 2 * wave, b))
    }
    h.closeSubpath()
    return h
}

func wink(_ pen: Pen, head: UInt32, eye: UInt32, cursor: UInt32) {
    pen.solid(ghost(306, 718, 290, 716), 56, head)
    pen.line([p(400, 432), p(464, 492), p(400, 552)], 52, eye)
    pen.line([p(548, 552), p(632, 552)], 52, cursor)
}

func outline(_ pen: Pen) {  // one eye is the cursor
    pen.stroke(ghost(300, 724, 288, 724), 52, white)
    pen.line([p(436, 470), p(436, 530)], 52, white)
    pen.line([p(556, 530), p(620, 530)], 52, teal)
}

func prompt(_ pen: Pen) {  // a ghost in the place of the block cursor
    pen.line([p(276, 392), p(396, 512), p(276, 632)], 68, white)
    pen.solid(ghost(532, 740, 376, 640), 40, teal)
    pen.line([p(596, 488), p(596, 508)], 40, 0x26282d)
    pen.line([p(676, 488), p(676, 508)], 40, 0x26282d)
}

let icons: [(name: String, draw: (Pen) -> Void)] = [
    ("wink", { $0.tile(); wink($0, head: white, eye: 0x282a2e, cursor: deepTeal) }),
    ("wink-light", { $0.tile(light: true); wink($0, head: dark, eye: white, cursor: teal) }),
    ("outline", { $0.tile(); outline($0) }),
    ("prompt", { $0.tile(); prompt($0) }),
]
try! FileManager.default.createDirectory(atPath: "variants", withIntermediateDirectories: true)
for icon in icons { icns(icon.draw, "variants/\(icon.name).icns") }
icns(icons[0].draw, "../Ghostty.icns")
save(picture(icons.map(\.draw), 480), "strip.png")
