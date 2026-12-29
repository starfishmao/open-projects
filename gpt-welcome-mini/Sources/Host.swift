import AppKit
import QuartzCore
import CoreGraphics

private let targetID = "com.openai.codex"
private let targetPath = "/Applications/ChatGPT.app"
private let prefs = UserDefaults.standard
private let previewOnly = CommandLine.arguments.contains("--preview-active")
private let observing = CommandLine.arguments.contains("--watch")
private func isChatGPT(_ app:NSRunningApplication) -> Bool {
    app.bundleIdentifier==targetID && app.bundleURL?.standardizedFileURL.path==targetPath
}
private func current() -> NSRunningApplication? {
    NSRunningApplication.runningApplications(withBundleIdentifier:targetID).first(where:isChatGPT)
}
private func selectedStrength() -> Breathing {
    guard let value=prefs.object(forKey:"breathingStrength") as? Int else { return .clear }
    return Breathing(rawValue:value) ?? .clear
}
private func isDark() -> Bool {
    switch prefs.integer(forKey:"appearance") {
    case 1: return false
    case 2: return true
    default: return NSApp.effectiveAppearance.bestMatch(from:[.darkAqua,.aqua]) == .darkAqua
    }
}
private struct TargetWindow {
    let id: CGWindowID
    let frame: CGRect
    let full: Bool
    // 只检查目标进程和窗口几何信息。 Only the process, on-screen bounds, level and window number are used.
    static func find(_ app:NSRunningApplication, match:CGWindowID? = nil) -> TargetWindow? {
        guard app.isActive, !app.isHidden, !app.isTerminated,
              let primary=NSScreen.screens.first,
              let windows=CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],kCGNullWindowID) as? [[String:Any]]
        else {return nil}
        for w in windows {
            guard (w[kCGWindowOwnerPID as String] as? pid_t)==app.processIdentifier,
                  (w[kCGWindowLayer as String] as? Int)==0,
                  let id=w[kCGWindowNumber as String] as? CGWindowID,match==nil || id==match,
                  (w[kCGWindowAlpha as String] as? Double ?? 1)>0.15,
                  let raw=w[kCGWindowBounds as String] as? [String:Any],
                  let r=CGRect(dictionaryRepresentation:raw as CFDictionary),
                  r.width>=430,r.height>=340 else {continue}
            let frame=CGRect(x:r.minX,y:primary.frame.maxY-r.maxY,width:r.width,height:r.height)
            let screens=NSScreen.screens.filter{$0.frame.intersects(frame)}
            if screens.isEmpty {continue}
            let full = screens.contains{abs($0.frame.minX-frame.minX)<1 && abs($0.frame.minY-frame.minY)<1 && abs($0.frame.width-frame.width)<1 && abs($0.frame.height-frame.height)<1}
            return TargetWindow(id:id,frame:frame,full:full)
        }
        return nil
    }
}
private final class Sheet: NSPanel {
    override var canBecomeKey:Bool {false}
    override var canBecomeMain:Bool {false}
}
private final class Drawing: NSView {
    var dark=false,full=false
    var elapsed=0.0
    var breath=0.0
    var strength=Breathing.clear
    var skip:(()->Void)?
    override func acceptsFirstMouse(for event:NSEvent?) -> Bool {true}
    override func mouseDown(with event:NSEvent) {skip?()}
    override func rightMouseDown(with event:NSEvent) {skip?()}
    override func otherMouseDown(with event:NSEvent) {skip?()}
    var draws=0
    override var isFlipped:Bool {true}
    override var isOpaque:Bool {false}
    override func draw(_ dirtyRect:NSRect) {
        guard let ctx=NSGraphicsContext.current?.cgContext else {return}
        MiniArt.paint(ctx,bounds.size,elapsed,dark,full,breath:breath,strength:strength)
        draws+=1
    }
}
private final class Player: NSObject {
    private var sheet:Sheet?
    private var view:Drawing?
    private var link:CADisplayLink?
    private var start=0.0, nextCheck=0.0
    private var target: NSRunningApplication?
    private var selected: CGWindowID=0
    private var watchdog:Timer?
    private var checkedOrder=false
    private var timing=LaunchTiming(adaptive:false)
    private var signals:StartupSignals?
    private var holding=false
    var isPlaying:Bool {sheet != nil}
    var onFinish:((Bool)->Void)?
    func play(_ app:NSRunningApplication, window:TargetWindow,adaptive:Bool,demo:Bool) {
        guard sheet==nil && app.isActive && isChatGPT(app) else {return}
        let p=Sheet(contentRect:window.frame,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
        let v=Drawing(frame:CGRect(origin:.zero,size:window.frame.size))
        holding=false
        timing=LaunchTiming(adaptive:adaptive)
        timing.strength=selectedStrength()
        v.strength=timing.strength
        if demo {timing.deadline=LaunchTiming.pause+2*timing.strength.period}
        signals=adaptive ? StartupSignals(pid:app.processIdentifier,created:app.launchDate ?? Date()) : nil
        v.skip={ [weak self] in self?.end(false) }
        v.dark=isDark()
        v.full=window.full
        v.wantsLayer=true
        v.layerContentsRedrawPolicy = .onSetNeedsDisplay
        p.hidesOnDeactivate=false
        p.isFloatingPanel=true
        p.level = .floating
        p.collectionBehavior=[.moveToActiveSpace,.fullScreenAuxiliary,.ignoresCycle,.transient]
        p.ignoresMouseEvents=true
        p.isMovable=false
        p.isOpaque=false
        p.hasShadow=false
        p.backgroundColor = .clear
        p.isReleasedWhenClosed=false
        p.animationBehavior = .none
        p.contentView=v
        p.setFrame(window.frame,display:false)
        sheet=p;view=v;target=app;selected=window.id
        v.needsDisplay=true
        p.orderFrontRegardless()
        p.displayIfNeeded()
        start=CACurrentMediaTime()
        nextCheck=start+0.06
        checkedOrder=false
        let clock=v.displayLink(target:self,selector:#selector(pulse(_:)))
        clock.preferredFrameRateRange = CAFrameRateRange(minimum:30,maximum:120,preferred:120)
        link=clock
        clock.add(to:.main,forMode:.common)
        // 休眠或切换屏幕时防止遮罩滞留。 A display can sleep or change while the animation runs.
        watchdog=Timer.scheduledTimer(withTimeInterval:timing.deadline+0.85,repeats:false) { [weak self] _ in self?.end(false) }
        if previewOnly { print("Playing",window.frame,"dark",v.dark,"fullscreen",v.full) }
    }
    @objc private func pulse(_ clock: CADisplayLink) {
        guard let app=target,let p=sheet,let v=view else {return}
        let now=CACurrentMediaTime()
        let elapsed=now-start
        guard app.isActive && !app.isHidden && !app.isTerminated else {end(false);return}
        if let source=signals, elapsed>=0.65 {
            let event=source.poll(elapsed)
            timing.signal(event,at:elapsed)
            if elapsed>=timing.deadline { signals=nil }
        }
        let state=timing.sample(elapsed)
        if state.motion>=MiniArt.length {end(true);return}
        let steady=holding && state.holding
        if holding != state.holding {
            holding=state.holding
            p.ignoresMouseEvents = !holding
            clock.preferredFrameRateRange = holding
                ? CAFrameRateRange(minimum:20,maximum:30,preferred:30)
                : CAFrameRateRange(minimum:30,maximum:120,preferred:120)
        }
        if now>=nextCheck {
            nextCheck=now+(holding ? 0.12 : 0.05)
            guard let window=TargetWindow.find(app,match:selected) else {end(false);return}
            if p.frame != window.frame {
                v.full=window.full
                p.setFrame(window.frame,display:false)
                v.needsDisplay=true
            }
            if previewOnly && !checkedOrder && elapsed>0.25 {
                let info=CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],kCGNullWindowID) as? [[String:Any]] ?? []
                let ids=info.compactMap{$0[kCGWindowNumber as String] as? CGWindowID}
                if let over=ids.firstIndex(of:CGWindowID(p.windowNumber)),let under=ids.firstIndex(of:selected) {
                    checkedOrder = over < under && p.frame==window.frame && p.ignoresMouseEvents
                }
                print("above target, aligned, click-through:",checkedOrder,"active target:",app.isActive)
            }
        }
        v.elapsed=state.motion
        v.breath=state.breath
        if steady {
            v.setNeedsDisplay(CGRect(x:v.bounds.midX-26,y:v.bounds.midY-26,width:52,height:52))
        } else {v.needsDisplay=true}
    }
    func end(_ finished:Bool) {
        guard let p=sheet else {return}
        link?.invalidate(); link=nil
        watchdog?.invalidate(); watchdog=nil
        let count=view?.draws ?? 0
        p.orderOut(nil)
        p.close()
        sheet=nil; view=nil; target=nil; signals=nil; holding=false
        if previewOnly { print("Finished",finished,"draws",count,"elapsed",CACurrentMediaTime()-start,"visible after",p.isVisible) }
        onFinish?(finished && (!previewOnly || (count>15 && checkedOrder && !p.isVisible)))
    }
}
private final class GPTWelcomeMini: NSObject,NSApplicationDelegate {
    private let player=Player()
    private var wait: Timer?
    private var armed: NSRunningApplication?
    private var seen: pid_t?
    private var manualPreview=false
    private var started=false
    private var settingsOpen=false
    func applicationDidFinishLaunching(_ notification:Notification) {
        NSApp.setActivationPolicy(.accessory)
        let nc=NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.willLaunchApplicationNotification,NSWorkspace.didLaunchApplicationNotification,NSWorkspace.didActivateApplicationNotification,NSWorkspace.didTerminateApplicationNotification,NSWorkspace.didDeactivateApplicationNotification] {
            nc.addObserver(self, selector:#selector(event(_:)), name:name,object:nil)
        }
        nc.addObserver(self,selector:#selector(interrupted),name:NSWorkspace.willSleepNotification,object:nil)
        nc.addObserver(self,selector:#selector(interrupted),name:NSWorkspace.activeSpaceDidChangeNotification,object:nil)
        let existing=current()
        seen=existing?.processIdentifier
        started=true
        if previewOnly {
            guard let app=existing,app.isActive else {print(tr("请先切换到 ChatGPT。","Bring ChatGPT to the front first."));exit(2)}
            player.onFinish={ ok in
                DispatchQueue.main.asyncAfter(deadline:.now()+0.1){exit(ok ? 0:3)}
            }
            arm(app,explicit:true)
            DispatchQueue.main.asyncAfter(deadline:.now()+9.0){exit(4)}
        } else if !observing {
            DispatchQueue.main.async{self.settings()}
        } else if let app=existing, let created=app.launchDate, created.timeIntervalSinceNow > -5 {
            arm(app)
        }
    }
    @objc private func interrupted() { player.end(false) }
    @objc private func event(_ n:Notification) {
        guard let app=n.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,isChatGPT(app) else {return}
        let pid=app.processIdentifier
        switch n.name {
        case NSWorkspace.didTerminateApplicationNotification:
            if seen==pid {seen=nil; clear(); player.end(false)}
        case NSWorkspace.didDeactivateApplicationNotification:
            player.end(false)
        default:
            if pid<=0 {return}
            if seen != pid {
                seen=pid
                arm(app)
            } else if armed != nil && app.isActive {
                armed=app
                poll()
            }
        }
    }
    private func clear(){ wait?.invalidate();wait=nil;armed=nil }
    private func arm(_ app:NSRunningApplication,explicit:Bool=false) {
        clear()
        guard explicit || !prefs.bool(forKey:"disabled") else {return}
        if player.isPlaying {return}
        seen=app.processIdentifier
        manualPreview=explicit
        armed=app
        let deadline=CACurrentMediaTime()+12
        wait=Timer.scheduledTimer(withTimeInterval:0.016,repeats:true) { [weak self] timer in
            guard let self else {timer.invalidate();return}
            if CACurrentMediaTime() > deadline {self.clear();return}
            self.poll()
        }
        poll()
    }
    private func poll() {
        guard let app=armed, let win=TargetWindow.find(app) else {return}
        clear()
        let follow = !prefs.bool(forKey:"fixedDuration")
        player.play(app,window:win,adaptive:!manualPreview && follow,demo:manualPreview && follow)
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool {
        if started && !settingsOpen && !previewOnly {DispatchQueue.main.async{self.settings()}}
        return false
    }
    private func replay() {
        clear()
        let cfg=NSWorkspace.OpenConfiguration()
        cfg.activates=true
        NSWorkspace.shared.openApplication(at:URL(fileURLWithPath:targetPath),configuration:cfg) { [weak self] app,_ in
            guard let app,isChatGPT(app) else {return}
            DispatchQueue.main.async {self?.arm(app,explicit:true)}
        }
    }
    private func settings(){
        guard !settingsOpen else{return}
        settingsOpen=true
        defer {settingsOpen=false}
        let dialog=NSAlert()
        dialog.messageText=tr("GPT Welcome Mini 开屏动画", "GPT Welcome Mini")
        dialog.informativeText=tr("启动时播放一次。等待期间单击可跳过。仅在本机匹配本次启动日志中的就绪标记。开启呼吸动画后，预览会展示两个周期。", "Plays once on launch. Click to skip while waiting. Readiness is checked locally in the current startup log. Preview shows two breathing cycles when enabled.")
        let options=NSView(frame:NSRect(x:0,y:0,width:325,height:139))
        let toggle=NSButton(checkboxWithTitle:tr("自动播放开屏动画", "Play automatically on launch"),target:nil,action:nil)
        toggle.frame=NSRect(x:0,y:111,width:286,height:24)
        toggle.state=prefs.bool(forKey:"disabled") ? .off : .on
        let follow=NSButton(checkboxWithTitle:tr("等待主界面时播放呼吸动画", "Breathe until the window is ready"),target:nil,action:nil)
        follow.frame=NSRect(x:0,y:81,width:320,height:24)
        follow.state=prefs.bool(forKey:"fixedDuration") ? .off : .on
        let intensity=NSTextField(labelWithString:tr("呼吸强度", "Breathing"))
        intensity.frame=NSRect(x:2,y:46,width:70,height:20)
        let levels=NSPopUpButton(frame:NSRect(x:82,y:41,width:195,height:30))
        levels.addItems(withTitles:Breathing.allCases.map{$0.label})
        levels.selectItem(at:selectedStrength().rawValue)
        let text=NSTextField(labelWithString:tr("外观", "Theme"))
        text.frame=NSRect(x:2,y:8,width:70,height:20)
        let choice=NSPopUpButton(frame:NSRect(x:82,y:3,width:195,height:30))
        choice.addItems(withTitles:[tr("跟随 macOS", "Match macOS"),tr("浅色", "Light"),tr("深色", "Dark")])
        choice.selectItem(at:max(0,min(2,prefs.integer(forKey:"appearance"))))
        [toggle,follow,intensity,levels,text,choice].forEach{options.addSubview($0)}
        dialog.accessoryView=options
        dialog.addButton(withTitle:tr("保存", "Save"))
        dialog.addButton(withTitle:tr("保存并预览", "Save & Preview"))
        dialog.addButton(withTitle:tr("取消", "Cancel"))
        NSApp.activate(ignoringOtherApps:true)
        let response=dialog.runModal()
        if response == .alertFirstButtonReturn || response == .alertSecondButtonReturn {
            prefs.set(toggle.state != .on,forKey:"disabled")
            prefs.set(follow.state != .on,forKey:"fixedDuration")
            prefs.set(levels.indexOfSelectedItem,forKey:"breathingStrength")
            prefs.set(choice.indexOfSelectedItem,forKey:"appearance")
            if response == .alertSecondButtonReturn {replay()}
        }
    }
}

@main struct Main {
    static func main() {
        let app=NSApplication.shared
        let helper=GPTWelcomeMini()
        app.delegate=helper
        withExtendedLifetime(helper) {app.run()}
    }
}
