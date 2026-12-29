import Foundation

private let chinese = Locale.preferredLanguages.first?.lowercased().hasPrefix("zh") ?? false
func tr(_ zh:String, _ en:String) -> String { chinese ? zh : en }


enum Breathing: Int, CaseIterable {
    case gentle, clear, strong
    var period:Double { [2.65, 2.00, 1.85][rawValue] }
    var contraction:Double { [0.032, 0.16, 0.22][rawValue] }
    var fade:Double { [0.30, 0.52, 0.65][rawValue] }
    var label:String { [tr("轻微", "Gentle"),tr("明显", "Distinct"),tr("更强", "Strong")][rawValue] }
}

enum LaunchSignal: Equatable {case none, routes, ready, splash, app}
struct LaunchTiming {
    static let pause=0.920, limit=30.0
    var strength:Breathing = .clear
    var deadline:Double
    init(adaptive:Bool){deadline=adaptive ? Self.limit : Self.pause}
    mutating func signal(_ event: LaunchSignal, at elapsed:Double) {
        let lag:Double
        switch event {
        case .none:return
        case .splash,.app:lag=0
        case .ready:lag=0.16
        case .routes:lag=1.20
        }
        deadline=min(deadline,max(Self.pause,elapsed+lag))
    }
    func sample(_ elapsed:Double)->(motion:Double, breath:Double, holding:Bool) {
        if elapsed<Self.pause {return(elapsed,0,false)}
        let waitDuration=max(0,min(deadline,elapsed)-Self.pause)
        let phase=waitDuration*(2*Double.pi/strength.period)
        let exit=max(0,elapsed-deadline)
        let progress=min(1,exit/0.140)
        let breath=(1-cos(phase))*0.5*(1-progress*progress*(3-2*progress))
        return (Self.pause+exit,breath,elapsed<deadline)
    }
}

// 只匹配本次启动的主进程日志。 Only the main-process startup stream belonging to this launch is eligible.
// 不保留或转发日志内容。 Never retain a line, forward content, or inspect other app data.
final class StartupSignals {
    private let root:URL, pid:Int32, created:Date
    private var input:FileHandle?
    private var cursor:UInt64=0
    private var tryAgain=0.0
    private(set) var found=false
    init(pid:Int32,created:Date,root:URL=FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Logs/com.openai.codex")) {
        self.pid=pid;self.created=created;self.root=root
    }
    deinit {try? input?.close()}
    private func locate() -> URL? {
        let fm=FileManager.default
        var dirs=Set<String>()
        let clock=DateFormatter()
        clock.locale=Locale(identifier:"en_US_POSIX")
        clock.dateFormat="yyyy/MM/dd"
        for zone in [TimeZone.current,TimeZone(secondsFromGMT:0)!] {
            clock.timeZone=zone
            for offset:Double in [-5,0,45] {dirs.insert(clock.string(from:created.addingTimeInterval(offset)))}
        }
        let match="-\(pid)-t0-i1-"
        for dir in dirs {
            let folder=root.appendingPathComponent(dir)
            guard let entries=try? fm.contentsOfDirectory(atPath:folder.path) else {continue}
            for name in entries where name.hasPrefix("codex-desktop-") && name.contains(match) && name.hasSuffix("-0.log") {
                let file=folder.appendingPathComponent(name)
                guard let meta=try? file.resourceValues(forKeys:[.creationDateKey,.isSymbolicLinkKey,.isRegularFileKey]),
                      meta.isRegularFile==true,meta.isSymbolicLink != true,let born=meta.creationDate,
                      (-5.0...45.0).contains(born.timeIntervalSince(created)) else {continue}
                return file
            }
        }
        return nil
    }
    static func classify(_ line:Substring)->LaunchSignal {
        guard line.contains(" info [electron-message-handler] "),line.contains("rendererWindowAppearance=primary") else {return .none}
        if line.contains("[startup][renderer] app routes mounted after ") {return .routes}
        guard line.contains(" client.performance.span "), line.contains(" outcome=success ") else {return .none}
        if line.contains(" name=desktop_startup_splash_v1 ") {return .splash}
        if line.contains(" name=desktop_startup_readiness_v1 ") {return .ready}
        if line.contains(" name=app_start ") {return .app}
        return .none
    }
    func poll(_ elapsed:Double)->LaunchSignal {
        guard elapsed>=tryAgain else {return .none}
        if input == nil {
            tryAgain=elapsed+0.25
            guard let file=locate(), let handle=try? FileHandle(forReadingFrom:file) else {return .none}
            input=handle
            found=true
        }
        tryAgain=elapsed+0.080
        guard let stream=input else {return .none}
        do {
            try stream.seek(toOffset:cursor)
            guard let bytes=try stream.read(upToCount:262144),!bytes.isEmpty else {return .none}
            guard let last=bytes.lastIndex(of:10) else {
                if bytes.count>=262144 {cursor+=UInt64(bytes.count)}
                return .none
            }
            cursor+=UInt64(last+1)
            var signal=LaunchSignal.none
            let lines=String(decoding:bytes[...last],as:UTF8.self)
            for line in lines.split(separator:"\n") {
                let item=Self.classify(line)
                switch item {
                case .splash,.app: return item
                case .ready:signal=item
                case .routes:if signal == .none {signal=item}
                case .none:break
                }
            }
            return signal
        } catch {
            try? stream.close()
            input=nil;cursor=0;tryAgain=elapsed+0.5
            return .none
        }
    }
}
