import CoreGraphics
import Foundation
import ImageIO
for n in [16,32,128,256,512] {
    for multiple in [1,2] {
        let total=n*multiple
        let c=CGContext(data:nil,width:total,height:total,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        let scale=Double(total)/1024
        c.scaleBy(x:scale,y:scale)
        func rgb(_ r:Double,_ g:Double,_ b:Double)->CGColor{CGColor(srgbRed:r/255,green:g/255,blue:b/255,alpha:1)}
        let rect=CGRect(x:100,y:100,width:824,height:824)
        let tile=CGPath(roundedRect:rect,cornerWidth:190,cornerHeight:190,transform:nil)
        c.saveGState()
        c.setShadow(offset:CGSize(width:0,height:-12*scale),blur:CGFloat(19*scale),color:CGColor(gray:0,alpha:0.26))
        c.setFillColor(rgb(24,27,43))
        c.addPath(tile);c.fillPath()
        c.restoreGState()
        c.addPath(tile);c.clip()
        let gradient=CGGradient(colorsSpace:CGColorSpace(name:CGColorSpace.sRGB)!,colors:[rgb(74,74,153),rgb(23,25,51)] as CFArray,locations:[0,1])!
        c.drawLinearGradient(gradient,start:CGPoint(x:350,y:925),end:CGPoint(x:620,y:105),options:[.drawsAfterEndLocation,.drawsBeforeStartLocation])
        c.translateBy(x:512,y:512)
        for i in 0..<6 {
            let petal=CGMutablePath()
            petal.move(to:CGPoint(x:2,y:65))
            petal.addCurve(to:CGPoint(x:175,y:240),control1:CGPoint(x:40,y:216),control2:CGPoint(x:104,y:279))
            petal.addCurve(to:CGPoint(x:2,y:65),control1:CGPoint(x:225,y:212),control2:CGPoint(x:193,y:107))
            c.addPath(petal)
            c.setFillColor(rgb(153+Double(i)*19,183+Double(i)*14,255))
            c.fillPath()
            c.rotate(by:Double.pi/3)
        }
        let file="build/Mini.iconset/icon_\(n)x\(n)"+(multiple==2 ? "@2x":"")+".png"
        let out=CGImageDestinationCreateWithURL(URL(fileURLWithPath:file) as CFURL,"public.png" as CFString,1,nil)!
        CGImageDestinationAddImage(out,c.makeImage()!,nil)
        CGImageDestinationFinalize(out)
    }
}
