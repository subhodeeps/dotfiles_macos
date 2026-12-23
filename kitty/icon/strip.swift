// Draws the four icons side by side as a vector PDF for the README.
// Rebuild:  cd ~/dotfiles_macos/kitty/icon && swift strip.swift strip.pdf
//           pdftocairo -png -transp -singlefile -scale-to-x 1920 -scale-to-y -1 strip.pdf strip
// The shapes are those of icon.swift, variants/wink-light.swift and variants/outline-carets.swift.
import AppKit
import SwiftUI

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
func rgb(_ h: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: cs, components: [CGFloat(h >> 16 & 255) / 255, CGFloat(h >> 8 & 255) / 255, CGFloat(h & 255) / 255, a])!
}
func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

// Each icon has a 1024 grid with an 824 tile, so neighboring tiles are 200 apart. k scales the page to points.
let k: CGFloat = 0.125, icons = 4
var page = CGRect(x: 0, y: 0, width: CGFloat(1024 * icons) * k, height: 1024 * k)
let c = CGContext(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, mediaBox: &page, nil)!

func line(_ pts: [CGPoint], _ w: CGFloat, _ color: CGColor) {
    c.addLines(between: pts); c.setLineWidth(w); c.setStrokeColor(color); c.strokePath()
}

func tile(_ top: UInt32, _ bottom: UInt32) {
    let t = Path(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824), cornerRadius: 212, style: .continuous).cgPath
    c.saveGState()
    c.setShadow(offset: CGSize(width: 0, height: -10 * k), blur: 22 * k, color: rgb(0, 0.32))
    c.addPath(t); c.setFillColor(rgb(bottom)); c.fillPath(); c.restoreGState()
    c.saveGState(); c.addPath(t); c.clip()
    c.drawLinearGradient(CGGradient(colorsSpace: cs, colors: [rgb(top), rgb(bottom)] as CFArray, locations: [0, 1])!,
                         start: p(512, 100), end: p(512, 924), options: [])
    c.restoreGState()
}

func wink(head: UInt32, eye: UInt32, cursor: UInt32) {
    let h = CGMutablePath()
    h.move(to: p(512, 736))
    h.addCurve(to: p(284, 540), control1: p(372, 736), control2: p(284, 664))
    h.addLine(to: p(284, 326)); h.addLine(to: p(418, 420)); h.addLine(to: p(606, 420)); h.addLine(to: p(740, 326)); h.addLine(to: p(740, 540))
    h.addCurve(to: p(512, 736), control1: p(740, 664), control2: p(652, 736)); h.closeSubpath()
    c.setFillColor(rgb(head)); c.setStrokeColor(rgb(head)); c.setLineWidth(56)
    c.addPath(h); c.drawPath(using: .fillStroke)
    line([p(388, 512), p(452, 572), p(388, 632)], 52, rgb(eye))
    line([p(560, 632), p(648, 632)], 52, rgb(cursor))
}

func outline() {
    let h = CGMutablePath()
    h.move(to: p(396, 716))
    h.addCurve(to: p(296, 560), control1: p(334, 690), control2: p(296, 632))
    h.addLine(to: p(296, 330)); h.addLine(to: p(420, 424)); h.addLine(to: p(604, 424)); h.addLine(to: p(728, 330)); h.addLine(to: p(728, 560))
    h.addCurve(to: p(628, 716), control1: p(728, 632), control2: p(690, 690))
    c.addPath(h); c.setLineWidth(56); c.setStrokeColor(rgb(0xf2f2f2)); c.strokePath()
    line([p(474, 724), p(550, 724)], 56, rgb(0x22c1c3))
}

func carets() {
    line([p(300, 520), p(392, 350), p(484, 520)], 60, rgb(0xf2f2f2))
    line([p(540, 520), p(632, 350), p(724, 520)], 60, rgb(0xf2f2f2))
    line([p(424, 690), p(600, 690)], 60, rgb(0x22c1c3))
}

// A white tile looks larger than a dark one of the same size.
func shrink(_ f: CGFloat) {
    c.translateBy(x: 512 * (1 - f), y: 512 * (1 - f)); c.scaleBy(x: f, y: f)
}

let drawings: [() -> Void] = [
    { tile(0x3a3d44, 0x222428); wink(head: 0xf4f4f2, eye: 0x282a2e, cursor: 0x0fa3a8) },
    { shrink(0.97); tile(0xffffff, 0xe6e7ea); wink(head: 0x2b2d32, eye: 0xf4f4f2, cursor: 0x22c1c3) },
    { tile(0x3a3d44, 0x222428); outline() },
    { tile(0x3a3d44, 0x222428); carets() },
]

c.beginPDFPage(nil)
c.translateBy(x: 0, y: page.height); c.scaleBy(x: k, y: -k)  // 1024 grid, y down
c.setLineCap(.round); c.setLineJoin(.round)
for draw in drawings { c.saveGState(); draw(); c.restoreGState(); c.translateBy(x: 1024, y: 0) }
c.endPDFPage(); c.closePDF()
