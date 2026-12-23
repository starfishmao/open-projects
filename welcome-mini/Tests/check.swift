import Foundation
import CoreGraphics
@main struct ArtCheck {
 static func main() {
    for strength in Breathing.allCases {
      for dark in [false,true] {
        var clock=LaunchTiming(adaptive:true)
        clock.strength=strength
        let exit=LaunchTiming.pause+strength.period*3.5
        clock.signal(.splash,at:exit)
        let ctx=CGContext(data:nil,width:1024,height:800,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.translateBy(x:0,y:800); ctx.scaleBy(x:2,y:-2)
        var diameters=[Double](),tones=[Int]()
        for t in [0.9,LaunchTiming.pause+strength.period*0.5, LaunchTiming.pause+strength.period,exit-0.002,exit,exit+0.2,exit+0.6] {
            let s=clock.sample(t)
            MiniArt.paint(ctx,CGSize(width:512,height:400),s.motion,dark,false,breath:s.breath,strength:strength)
            let buf=ctx.data!.assumingMemoryBound(to:UInt8.self)
            let center=buf[400*ctx.bytesPerRow+512*4+3]
            if t<=exit {precondition(center==255)} else {precondition(center==0);continue}
            var maxY=0,minY=800
            var contrast=0
            for y in 350..<450 {
                for x in 462..<562 {
                    let v=Int(buf[y*ctx.bytesPerRow+x*4])
                    let d=dark ? v-24 : 255-v
                    contrast=max(contrast,d)
                    if Double(d)>Double(dark ? 231:255)*(1-strength.fade*s.breath)/2 {
                        maxY=max(y,maxY);minY=min(y,minY)
                    }
                }
            }
            diameters.append(Double(maxY-minY+1)/2)
            tones.append(contrast)
        }
        print(strength, dark ? "dark":"light","diameter (pt)",diameters,"contrast",tones)
        precondition(diameters[0]==44 && diameters[2]==44 && abs(diameters[1]-44*(1-strength.contraction))<1.1)
        precondition(abs(Double(tones[1])/Double(tones[0])-(1-strength.fade))<0.02)
        precondition(tones[3]==tones[4])
        let after=clock.sample(exit+0.141)
        precondition(after.breath==0 && abs(after.motion-1.061)<0.001)
      }
    }
    print("外观及退场测试通过 / All theme, intensity, release and opacity checks passed")
 }
}
