import AppKit
// The letters of the title in frame.glsl: 95 of 16 x 30 pixels, 2 bits for each pixel, so one uint for each row.
//     swift ghostty/title-font.swift ~/Library/Fonts/JetBrainsMonoNLNerdFontMono-Medium.ttf
// prints the table FONT, which replaces the one in frame.glsl.
let W = 16, H = 30, base = 23
let url = URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL
let d = (CTFontManagerCreateFontDescriptorsFromURL(url) as! [CTFontDescriptor])[0]
let font = CTFontCreateWithFontDescriptor(d, CGFloat(W) / 0.6, nil)
var out: [String] = []
for c in 32...126 {
    var buf = [UInt8](repeating: 0, count: W * H)
    let ctx = CGContext(data: &buf, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0)!
    ctx.setShouldSmoothFonts(false); ctx.setFillColor(gray: 1, alpha: 1)
    var u = UniChar(c), g = CGGlyph(0); CTFontGetGlyphsForCharacters(font, &u, &g, 1)
    var p = CGPoint(x: 0, y: H - base); CTFontDrawGlyphs(font, &g, &p, 1, ctx)
    ctx.flush()
    for y in 0..<H { var r: UInt32 = 0; for x in 0..<W { r |= UInt32((Int(buf[y * W + x]) * 3 + 127) / 255) << UInt32(2 * x) }; out.append(String(format: "%uu", r)) }
}
print("const uint FONT[\(out.count)] = uint[\(out.count)](")
for i in stride(from: 0, to: out.count, by: 30) { print("    " + out[i..<min(i + 30, out.count)].joined(separator: ", ") + (i + 30 < out.count ? "," : "")) }
print(");")
