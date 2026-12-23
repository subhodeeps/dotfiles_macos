// A clean desktop for screenshots: hides all open apps and covers the screen with a wallpaper.
// Usage: swift desktop.swift WALLPAPER
//
// Prints its process number and the free area of the screen (x, y, width, height), in points. Each line of input is
// answered with the process numbers of all windows, the front one first. At the end of the input the apps come back.
import AppKit

func windows() -> [pid_t] {
    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as! [[String: Any]]
    return list.filter { $0[kCGWindowLayer as String] as? Int == 0 }.map { $0[kCGWindowOwnerPID as String] as! pid_t }
}

func answer(_ numbers: [Int]) {
    print(numbers.map(String.init).joined(separator: " "))
    fflush(stdout)
}

func wait(_ seconds: Double) {
    RunLoop.main.run(until: Date() + seconds)
}

let session = CGSessionCopyCurrentDictionary() as? [String: Any]
if session?["CGSSessionScreenIsLocked"] as? Int == 1 {
    exit(1)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
var apps: [NSRunningApplication] = []   // the front one first
for number in windows() {
    if let owner = NSRunningApplication(processIdentifier: number), owner.activationPolicy == .regular, !apps.contains(owner) {
        apps.append(owner)
    }
}

let screen = NSScreen.main!
let wallpaper = CALayer()
wallpaper.contents = NSImage(contentsOfFile: CommandLine.arguments[1])
wallpaper.contentsGravity = .resizeAspectFill
wallpaper.masksToBounds = true
let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
view.layer = wallpaper
view.wantsLayer = true
let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
window.contentView = view
window.orderFrontRegardless()
wait(0.2)
apps.forEach { $0.hide() }
wait(1)

let area = screen.visibleFrame
answer([Int(getpid()), Int(area.minX), Int(screen.frame.maxY - area.maxY), Int(area.width), Int(area.height)])

DispatchQueue.global().async {
    while readLine() != nil {
        DispatchQueue.main.sync { answer(windows().map(Int.init)) }
    }
    DispatchQueue.main.async {
        for owner in apps.reversed() {
            owner.unhide()
            wait(0.1)
        }
        apps.first?.activate(options: .activateAllWindows)
        wait(0.4)
        exit(0)
    }
}
app.run()
