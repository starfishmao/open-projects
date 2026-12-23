import AppKit
import QuartzCore

enum MiniArt {
    static let length = 1.5
    static let keys = try! JSONDecoder().decode([[Double]].self, from: Data("""
[
[94.0,0.549,80.0,20.502,0.0,-6.164,-7.564,-9.218,-8.944,-11.629,-11.72,-14.352,-13.759,-14.574,-13.958,-14.799,-14.155,-15.023,-14.352,-17.316,-16.276,-18.48,-19.199,-18.836,-22.112,-19.496,-28.773,-13.689,-35.286,-6.948,-35.067,-4.119,-34.9,-0.726,-33.93,0.945,-31.696,-0.476,-29.122,-2.566,-26.625,-3.26,-23.591,-3.65,-22.538,-3.804,-21.423,-4.031,-20.328,-5.118,-16.183,-5.004,-11.384,-6.164,-7.564],
[125.0,0.696,57.0,20.409,0.0,-7.702,-4.644,-10.73,-6.029,-12.655,-9.022,-14.61,-11.611,-14.8,-11.887,-14.986,-12.167,-15.207,-12.42,-17.523,-15.423,-19.963,-18.803,-19.972,-22.787,-20.127,-29.549,-14.648,-35.812,-7.884,-36.393,-4.395,-36.435,-0.056,-35.496,1.89,-32.476,0.111,-29.546,-2.341,-26.625,-3.38,-23.167,-3.999,-22.014,-4.435,-20.788,-5.001,-19.601,-7.278,-14.956,-7.591,-9.537,-7.702,-4.644],
[156.0,0.778,43.6,20.76,0.0,-8.151,-2.184,-11.182,-3.409,-13.446,-6.127,-15.215,-8.819,-15.381,-9.147,-15.556,-9.472,-15.746,-9.789,-17.752,-13.886,-20.775,-17.828,-20.889,-22.558,-21.201,-29.969,-14.851,-36.796,-7.442,-37.103,-3.898,-37.186,0.287,-35.964,2.356,-33.155,-0.144,-30.118,-2.5,-26.549,-4.65,-23.095,-5.385,-21.781,-6.192,-20.508,-6.811,-19.127,-9.444,-13.89,-9.64,-7.532,-8.151,-2.184],
[187.0,0.832,34.8,21.048,0.858,-8.761,-0.784,-11.701,-1.96,-14.087,-4.434,-15.894,-6.997,-16.099,-7.33,-16.302,-7.663,-16.479,-8.01,-18.433,-12.732,-21.198,-17.369,-21.474,-22.582,-21.674,-30.544,-14.643,-37.694,-6.669,-37.519,-3.295,-37.546,0.512,-36.299,2.625,-33.73,-0.04,-30.371,-3.105,-26.939,-5.647,-23.329,-6.59,-21.969,-7.458,-20.548,-8.1,-19.015,-11.09,-13.321,-10.394,-6.286,-8.761,-0.784],
[218.0,0.869,28.6,21.365,2.389,-9.336,0.417,-12.481,-0.086,-15.242,-2.385,-16.827,-5.096,-17.01,-5.463,-17.19,-5.832,-17.343,-6.213,-18.899,-11.559,-21.45,-16.731,-21.914,-22.331,-22.262,-30.501,-14.868,-37.928,-6.713,-37.804,-3.325,-37.722,0.761,-36.771,2.784,-34.031,-0.262,-30.573,-3.684,-27.006,-6.813,-23.461,-8.053,-22.188,-9.15,-20.767,-9.901,-19.147,-13.744,-12.932,-10.485,-5.546,-9.336,0.417],
[249.0,0.897,23.8,21.536,3.654,-10.229,1.015,-13.338,0.517,-16.376,-1.113,-17.762,-4.079,-17.915,-4.472,-18.083,-4.862,-18.206,-5.266,-19.547,-11.0,-21.737,-16.603,-22.238,-22.497,-22.459,-30.822,-14.667,-38.35,-6.263,-38.008,-2.951,-37.901,0.768,-36.847,2.951,-34.375,-0.18,-30.814,-4.152,-27.303,-7.621,-23.77,-8.956,-22.519,-10.227,-21.164,-11.041,-19.516,-15.356,-12.986,-10.275,-5.274,-10.229,1.015],
[280.0,0.917,20.0,21.766,4.69,-10.787,1.398,-13.677,0.748,-17.134,-0.048,-18.442,-3.074,-18.621,-3.468,-18.741,-3.881,-18.87,-4.292,-20.069,-10.333,-21.934,-16.293,-22.476,-22.436,-22.673,-30.959,-14.734,-38.472,-6.28,-38.192,-2.939,-38.026,0.831,-37.138,3.071,-34.575,-0.346,-30.966,-4.533,-27.62,-8.223,-24.077,-9.686,-22.925,-11.004,-21.555,-11.908,-19.913,-15.95,-13.135,-10.789,-5.332,-10.787,1.398],
[311.0,0.933,16.9,21.912,5.554,-11.444,1.685,-14.115,0.76,-17.852,0.368,-19.158,-2.562,-19.317,-2.97,-19.431,-3.392,-19.522,-3.818,-20.585,-10.054,-22.218,-16.233,-22.691,-22.546,-22.75,-31.01,-15.016,-38.416,-6.602,-38.309,-3.198,-38.195,1.036,-37.427,3.107,-34.654,-0.579,-31.092,-4.908,-27.812,-8.816,-24.333,-10.275,-23.147,-11.757,-21.892,-12.655,-20.202,-16.165,-13.234,-11.167,-5.303,-11.444,1.685],
[373.0,0.956,12.1,22.163,6.858,-12.606,2.161,-15.139,0.908,-18.645,0.553,-20.312,-1.892,-20.465,-2.31,-20.539,-2.752,-20.619,-3.191,-21.324,-9.759,-22.69,-16.291,-22.914,-22.885,-22.777,-31.574,-14.512,-38.88,-5.921,-38.465,-2.668,-38.271,1.219,-37.388,3.302,-34.87,-0.808,-31.406,-5.323,-28.183,-9.626,-24.859,-11.188,-23.69,-12.815,-22.447,-13.693,-20.661,-16.183,-13.349,-11.927,-5.09,-12.606,2.161],
[435.0,0.971,8.6,22.347,7.812,-13.325,2.346,-15.944,1.368,-18.853,0.266,-21.066,-1.384,-21.285,-1.776,-21.311,-2.245,-21.375,-2.688,-21.925,-9.476,-22.9,-16.246,-23.093,-23.056,-22.749,-31.479,-15.022,-38.623,-6.636,-38.569,-3.134,-38.518,1.15,-37.701,3.416,-35.04,-0.854,-31.656,-5.648,-28.583,-10.111,-25.307,-11.702,-24.097,-13.638,-23.07,-14.362,-21.082,-15.883,-13.469,-12.986,-5.217,-13.325,2.346],
[559.0,0.989,4.35,22.527,8.976,-14.526,2.624,-17.035,1.582,-19.53,0.192,-21.95,-1.104,-22.322,-1.397,-22.355,-1.908,-22.381,-2.351,-22.612,-9.391,-23.406,-16.427,-23.301,-23.468,-22.674,-31.898,-14.767,-38.815,-6.387,-38.659,-2.938,-38.613,0.74,-37.735,3.411,-35.502,-0.687,-31.882,-6.1,-29.118,-10.738,-25.872,-12.411,-24.722,-14.6,-23.79,-15.169,-21.657,-15.744,-13.653,-14.04,-5.221,-14.526,2.624],
[755.0,1.0,0.0,21.98,10.06,-15.8,2.22,-17.97,0.97,-20.68,-0.6,-22.85,-1.85,-23.06,-1.97,-23.2,-2.21,-23.2,-2.46,-23.2,-8.84,-23.2,-15.51,-23.2,-21.89,-23.2,-30.88,-15.91,-38.17,-6.92,-38.17,-3.39,-38.17,-0.03,-37.07,2.8,-35.03,-2.78,-31.81,-8.57,-28.47,-14.15,-25.25,-15.17,-24.66,-15.8,-23.57,-15.8,-22.39,-15.8,-14.18,-15.8,-5.99,-15.8,2.22]
]
""".utf8))
    static let pen = 2.87
    static let core = 10.06 + pen
    static let sqrt3 = sqrt(3.0)
    static let begin: [[Double]] = [[0,0,164] + Array(keys[0].dropFirst(3))] + keys
    static let zoom: [[Double]] = [[0,0],[0.09,0.031],[0.20,0.147],[0.36,0.374],[0.53,0.596],[0.70,0.772],[0.86,0.905],[1,1],[1.15,1.1]]
    static let dark = CGColor(srgbRed:24/255,green:24/255,blue:24/255,alpha:1)
    static let white = CGColor(gray:1,alpha:1)
    static let black = CGColor(gray:0,alpha:1)
    static let dotColors = [(255.0,95.0,87.0),(254,188,46),(40,200,64)].map { CGColor(srgbRed:$0.0/255, green:$0.1/255, blue:$0.2/255, alpha:1) }
    static func smooth(_ u:Double)->Double {u*u*(3-2*u)}
    static func tangent(_ a:Double,_ b:Double)->Double { a*b > 0 ? (2*a*b/(a+b)) : 0 }
    static func sample(_ table:[[Double]],_ t:Double) -> [Double] {
        if t<=table[0][0] {return table[0]}
        guard let i=table.firstIndex(where:{$0[0]>=t}) else {return table.last!}
        let a=table[i-1],b=table[i],dt=b[0]-a[0],u=(t-a[0])/dt,v=1-u
        return a.indices.map { j in
            let slope=(b[j]-a[j])/dt
            let left=i>1 ? (a[j]-table[i-2][j])/(a[0]-table[i-2][0]) : slope
            let right=i+1<table.count ? (table[i+1][j]-b[j])/(table[i+1][0]-b[0]) : 0
            let correction=v*tangent(left,slope)-u*tangent(slope,right)
            return a[j]+(b[j]-a[j])*smooth(u)+dt*u*v*correction
        }
    }
    static func hex(_ a:Double,_ p:CGMutablePath) {
        if a<0.001 { return }
        for n in 0..<6 {
            let theta=Double(n)*Double.pi/3
            let v=CGPoint(x:sin(theta)*2*a/sqrt3,y:-cos(theta)*2*a/sqrt3)
            if n==0 {p.move(to:v)} else {p.addLine(to:v)}
        }
        p.closeSubpath()
    }
    static func shape(_ frame:[Double])->CGPath {
        let p=CGMutablePath(),r=frame[3],off=44.87-r
        let tip=off*sqrt3/2+sqrt(r*r-off*off/4)
        for i in 0..<6 {
            let a=(-106.91+60*Double(i))*Double.pi/180
            let c=CGPoint(x:off*cos(a),y:off*sin(a))
            let b=a-Double.pi/6, e=a+Double.pi/6
            let start=atan2(tip*sin(b)-c.y,tip*cos(b)-c.x)
            let end=atan2(tip*sin(e)-c.y,tip*cos(e)-c.x)
            p.addArc(center:c,radius:r,startAngle:start,endAngle:end,clockwise:false)
        }
        p.closeSubpath()
        for i in 0..<6 {
            let t=CGAffineTransform(rotationAngle: Double(i) * .pi/3)
            func point(_ j:Int)->CGPoint {CGPoint(x:frame[j],y:frame[j+1]).applying(t)}
            p.move(to:point(5))
            for j in stride(from:7,to:frame.count,by:6) {
                p.addCurve(to:point(j+4),control1:point(j),control2:point(j+2))
            }
            p.closeSubpath()
        }
        hex(frame[4],p)
        return p
    }
    static let still=shape(keys.last!)
    static let lines:CGPath = {
        let a=core, r=19.11, x=r-2*a, y = -21.89
        let end=Double.pi/3-acos((-2*a-(x+sqrt3*y)/2)/r)
        let bend=1.35/sqrt3
        let petal=CGMutablePath()
        petal.move(to:CGPoint(x:0,y:2*a/sqrt3))
        petal.addLine(to:CGPoint(x:-2*a+bend*sqrt3/2,y:bend/2))
        petal.addQuadCurve(to:CGPoint(x:-2*a,y:-bend),control:CGPoint(x:-2*a,y:0))
        petal.addLine(to:CGPoint(x:-2*a,y:y))
        petal.addArc(center:CGPoint(x:x,y:y),radius:r,startAngle:.pi,endAngle:end,clockwise:false)
        let p=CGMutablePath()
        for i in 0..<6 { p.addPath(petal,transform:CGAffineTransform(rotationAngle:Double(i) * .pi/3)) }
        return p
    }()
    // 翻转坐标系，透明区域露出真实窗口。 In flipped window points. The actual ChatGPT surface shows through the cutout.
    static func paint(_ c:CGContext,_ size:CGSize,_ seconds:Double,_ isDark:Bool,_ full:Bool, breath:Double=0, strength:Breathing = .clear) {
        let bounds=CGRect(origin:.zero,size:size)
        c.clear(bounds)
        let t=seconds*1000
        if t>=1500 {return}
        let cx=size.width/2,cy=size.height/2
        let ink=isDark ? white : black, surface=isDark ? dark : white
        c.saveGState()
        if !full {
            c.addPath(CGPath(roundedRect:bounds,cornerWidth:16,cornerHeight:16,transform:nil))
            c.clip()
        }
        let f=t<755 ? sample(begin,t) : keys.last!
        var k=0.5*f[1],theta=f[2]*Double.pi/180,nib=pen
        if t>920 {
            let u=min(1.0,(t-920)/548)
            let limit=(hypot(cx,cy)+5)/5.03
            let magnification=pow(limit,sample(zoom,u)[1])
            nib=pen*sqrt(magnification)
            k=(5.03*magnification+nib/2)/core
            theta -= 150.0 * .pi/180*smooth(u)
        }
        c.setFillColor(surface)
        if t<1000 { c.fill(bounds) }
        c.saveGState()
        c.translateBy(x:cx,y:cy)
        c.rotate(by:theta)
        k=max(k*(1-strength.contraction*breath),0.0001)
        c.scaleBy(x:k,y:k)
        if t>=1000 {
            let opening=CGMutablePath()
            hex(core,opening)
            let d=hypot(cx,cy)/k+8
            c.addRect(CGRect(x:-d,y:-d,width:2*d,height:2*d))
            c.addPath(opening)
            c.drawPath(using:.eoFill)
            if t<1090 {
                c.setAlpha(1-smooth((t-1000)/90))
                c.addPath(opening); c.fillPath()
                c.setAlpha(1)
            }
        }
        c.setAlpha(1-strength.fade*breath)
        if t>920 {
            c.setStrokeColor(ink)
            c.setLineWidth(nib/k)
            c.setLineCap(.round);c.setLineJoin(.round)
            c.addPath(lines); c.strokePath()
        } else if t>0 {
            c.setFillColor(ink)
            c.addPath(t<755 ? shape(f) : still)
            c.drawPath(using:.eoFill)
        }
        c.restoreGState()
        if !full && t<1460 {
            if t>1400 {c.setAlpha(1-smooth((t-1400)/60))}
            for n in 0..<3 {
                c.setFillColor(dotColors[n])
                c.fillEllipse(in:CGRect(x:16+23*n,y:15,width:14,height:14))
            }
        }
        c.restoreGState()
    }
}
