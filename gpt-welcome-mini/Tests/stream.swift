import Foundation
@main struct Simulate {
 static func main() throws {
    let fm=FileManager.default
    let dir=fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fm.removeItem(at:dir) }
    let start=Date()
    let date=DateFormatter()
    date.locale=Locale(identifier:"en_US_POSIX");date.dateFormat="yyyy/MM/dd"
    let folder=dir.appendingPathComponent(date.string(from:start))
    try fm.createDirectory(at:folder,withIntermediateDirectories:true)
    let pid=Int32.random(in:10000...99999)
    let file=folder.appendingPathComponent("codex-desktop-demo-\(pid)-t0-i1-080101-0.log")
    let signal=StartupSignals(pid:pid,created:start,root:dir)
    precondition(signal.poll(0.65) == .none && !signal.found)
    let sample="2026-12-23T08:00:00.100Z info [electron-message-handler] client.performance.span name=desktop_startup_splash_v1 outcome=success rendererWindowAppearance=primary rendererWindowVisible=true\n"
    try sample.replacingOccurrences(of:"success",with:"aborted").write(to:file,atomically:true,encoding:.utf8)
    let handle=try FileHandle(forWritingTo:file)
    try handle.seekToEnd()
    precondition(signal.poll(1.0) == .none && signal.found)
    try handle.write(contentsOf:Data((String(repeating:"x",count:151000)+"\n"+sample.replacingOccurrences(of:"primary",with:"other")).utf8))
    precondition(signal.poll(1.2) == .none)
    try handle.write(contentsOf:Data(sample.prefix(92).utf8))
    precondition(signal.poll(1.5) == .none)
    try handle.write(contentsOf:Data(sample.dropFirst(92).utf8))
    precondition(signal.poll(1.7) == .splash)
    print("日志分段测试通过 / Late file creation, unrelated window, aborted events, long lines, split writes: pass")
    for time in [0.0,0.92,2.24,7.3,15.0,28.7] {
        var t=LaunchTiming(adaptive:true); t.signal(.splash,at:time)
        for delta in [-0.001,0,0.001,0.04,0.15,0.32,0.60] {
            let mark=max(time,0.92)+delta
            let state=t.sample(mark)
            precondition(abs(state.motion-min(mark,0.92+max(0,delta)))<0.00001)
            precondition(state.breath>=0 && state.breath<=1)
        }
    }
    print("启动节奏测试通过 / Fast/slow launch motion, pause and exit: pass")
 }
}
