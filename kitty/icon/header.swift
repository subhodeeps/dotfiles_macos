// Makes the icon at the start of the README from an icon of 1024 pixels: the tile at the upper left, without its shadow.
// The free space on the right and below (12 of 84 points) keeps the text and the screenshot away from it.
// Rebuild:  cd ~/dotfiles_macos/kitty/icon && swift header.swift variants/wink.png header.png
import AppKit
import SwiftUI

let icon = NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))!.cgImage!
let c = CGContext(data: nil, width: 961, height: 961, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
c.addPath(Path(roundedRect: CGRect(x: 0, y: 137, width: 824, height: 824), cornerRadius: 212, style: .continuous).cgPath)
c.clip()
c.draw(icon, in: CGRect(x: -100, y: 37, width: 1024, height: 1024))
try! NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
