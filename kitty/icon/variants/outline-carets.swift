// Source for outline (a) and carets (c).  usage: swift outline-carets.swift <a|c> <size px> <out.png>
import AppKit
import SwiftUI
let args=CommandLine.arguments, v=args[1], n=Int(args[2])!
let cs=CGColorSpace(name:CGColorSpace.sRGB)!
func col(_ h:UInt32,_ a:CGFloat=1)->CGColor{CGColor(colorSpace:cs,components:[CGFloat(h>>16&255)/255,CGFloat(h>>8&255)/255,CGFloat(h&255)/255,a])!}
let c=CGContext(data:nil,width:n,height:n,bitsPerComponent:8,bytesPerRow:0,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
c.translateBy(x:0,y:CGFloat(n)); c.scaleBy(x:CGFloat(n)/1024,y:-CGFloat(n)/1024)   // 1024 grid, y down
let tile=Path(roundedRect:CGRect(x:100,y:100,width:824,height:824),cornerRadius:212,style:.continuous).cgPath
c.saveGState(); c.setShadow(offset:CGSize(width:0,height:-10*CGFloat(n)/1024),blur:22*CGFloat(n)/1024,color:col(0,0.32)); c.addPath(tile); c.setFillColor(col(0x282a2e)); c.fillPath(); c.restoreGState()
c.saveGState(); c.addPath(tile); c.clip()
c.drawLinearGradient(CGGradient(colorsSpace:cs,colors:[col(0x3a3d44),col(0x222428)] as CFArray,locations:[0,1])!,start:CGPoint(x:512,y:100),end:CGPoint(x:512,y:924),options:[])
c.restoreGState()
let ink=col(0xf2f2f2), teal=col(0x22c1c3)
func stroke(_ p:CGPath,_ w:CGFloat,_ k:CGColor){c.addPath(p);c.setLineWidth(w);c.setLineCap(.round);c.setLineJoin(.round);c.setStrokeColor(k);c.strokePath()}
func poly(_ q:[(CGFloat,CGFloat)])->CGPath{let p=CGMutablePath();p.move(to:CGPoint(x:q[0].0,y:q[0].1));q.dropFirst().forEach{p.addLine(to:CGPoint(x:$0.0,y:$0.1))};return p}
func head(open:Bool)->CGMutablePath{ let p=CGMutablePath()
 p.move(to:CGPoint(x:396,y:716)); p.addCurve(to:CGPoint(x:296,y:560),control1:CGPoint(x:334,y:690),control2:CGPoint(x:296,y:632))
 p.addLine(to:CGPoint(x:296,y:330)); p.addLine(to:CGPoint(x:420,y:424)); p.addLine(to:CGPoint(x:604,y:424)); p.addLine(to:CGPoint(x:728,y:330)); p.addLine(to:CGPoint(x:728,y:560))
 p.addCurve(to:CGPoint(x:628,y:716),control1:CGPoint(x:728,y:632),control2:CGPoint(x:690,y:690)); if !open {p.closeSubpath()}; return p }
switch v {
case "a": stroke(head(open:true),56,ink); stroke(poly([(474,724),(550,724)]),56,teal)            // head outline; the chin is the cursor
case "b": let h=head(open:false); c.addPath(h); c.setFillColor(ink); c.fillPath(); stroke(h,56,ink)  // solid head; the eyes are a prompt
          stroke(poly([(398,508),(454,560),(398,612)]),44,col(0x282a2e)); stroke(poly([(560,612),(640,612)]),44,col(0x0f9fa3))
default:  stroke(poly([(300,520),(392,350),(484,520)]),60,ink); stroke(poly([(540,520),(632,350),(724,520)]),60,ink); stroke(poly([(424,690),(600,690)]),60,teal) // two carets and a cursor
}
try! NSBitmapImageRep(cgImage:c.makeImage()!).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:args[3]))
