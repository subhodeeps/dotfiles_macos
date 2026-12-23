// Draws the picture that chats and social networks show for a link to a repository (1280 x 640 pixels).
// Usage: swift social.swift OUT.png TITLE TEXT ICON...
//
//   cd ~/dotfiles_macos/utils
//   swift social.swift ../screenshot/social.png Dotfiles "Kitty, Ghostty and zsh on two Macs" ../kitty/icon/variants/wink.png ../ghostty/Ghostty.icns
//   P=~/Documents/purrtex/icon; swift social.swift $P/social.png purrtex "LaTeX in Kitty, Ghostty and Claude Code" $P/icon.png
//
// GitHub takes it only through its website: Settings of the repository, General, Social preview.
import AppKit
import SwiftUI

let arguments = CommandLine.arguments, width: CGFloat = 1280, height: CGFloat = 640
let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(width), pixelsHigh: Int(height), bitsPerSample: 8, samplesPerPixel: 4,
                              hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
let context = NSGraphicsContext(bitmapImageRep: bitmap)!
NSGraphicsContext.current = context
context.imageInterpolation = .high
NSGradient(starting: NSColor(white: 1, alpha: 1), ending: NSColor(red: 0.88, green: 0.90, blue: 0.93, alpha: 1))!
    .draw(in: NSRect(x: 0, y: 0, width: width, height: height), angle: -90)

// Everything is centered, because some apps cut the picture to a square.
let files = arguments.dropFirst(4), size: CGFloat = 280, gap: CGFloat = 48
var x = (width - CGFloat(files.count) * size - CGFloat(files.count - 1) * gap) / 2
for file in files {
    let icon = NSImage(contentsOfFile: file)!
    let pixels = icon.representations.map(\.pixelsWide).max()!
    // The tile has 824 of 1024 units, with a margin of 100. In the icon of a README (961 units) it is at the upper left.
    let units: CGFloat = pixels == 961 ? 961 : 1024, margin: CGFloat = pixels == 961 ? 0 : 100, scale = size / 824
    let tile = NSRect(x: x, y: 290, width: size, height: size)
    context.cgContext.saveGState()
    context.cgContext.addPath(Path(roundedRect: tile, cornerRadius: 212 * scale, style: .continuous).cgPath)
    context.cgContext.clip()
    icon.draw(in: NSRect(x: x - margin * scale, y: tile.maxY + (margin - units) * scale, width: units * scale, height: units * scale))
    context.cgContext.restoreGState()
    x += size + gap
}

func write(_ text: String, _ font: NSFont, _ gray: CGFloat, _ y: CGFloat) {
    let line = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: NSColor(white: gray, alpha: 1)])
    line.draw(at: NSPoint(x: (width - line.size().width) / 2, y: y))
}
write(arguments[2], .systemFont(ofSize: 92, weight: .bold), 0.13, 146)
write(arguments[3], .systemFont(ofSize: 36), 0.35, 84)
try! bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: arguments[1]))
