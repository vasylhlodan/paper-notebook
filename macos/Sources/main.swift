// Paper Notebook for macOS
// A native AppKit shell around the shared notebook (index.html), adding what a Mac app should have:
// a real menu bar, files on disk, native save/open/print, notifications, a Dock badge and haptics.

import AppKit
import WebKit
@preconcurrency import UserNotifications

// MARK: - Storage: every notebook is a plain JSON file in Application Support

final class Store {
    let dir: URL
    private var pending: [String: String?] = [:]
    private var flushWork: DispatchWorkItem?

    init() {
        if let custom = ProcessInfo.processInfo.environment["PAPER_DATA_DIR"] {
            dir = URL(fileURLWithPath: custom, isDirectory: true)   // tests never touch real notebooks
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            dir = base.appendingPathComponent("Paper Notebook/Data", isDirectory: true)
        }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    private func url(for key: String) -> URL {
        let safe = key.replacingOccurrences(of: "/", with: "_")
        return dir.appendingPathComponent(safe + ".json")
    }

    /// Everything stored so far, or nil on the very first launch.
    func loadAll() -> [String: String]? {
        guard let files = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil),
              !files.isEmpty else { return nil }
        var out: [String: String] = [:]
        for f in files where f.pathExtension == "json" {
            if let s = try? String(contentsOf: f, encoding: .utf8) {
                out[f.deletingPathExtension().lastPathComponent] = s
            }
        }
        return out.isEmpty ? nil : out
    }

    func set(_ key: String, _ value: String?) {
        pending[key] = value
        flushWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.flush() }
        flushWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
    }

    func flush() {
        flushWork?.cancel()
        for (key, value) in pending {
            let u = url(for: key)
            if let value { try? value.write(to: u, atomically: true, encoding: .utf8) }
            else { try? FileManager.default.removeItem(at: u) }
        }
        pending.removeAll()
    }
}

// MARK: - A strip under the transparent titlebar that moves the window

final class DragStrip: NSView {
    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 { window?.performZoom(nil) } else { window?.performDrag(with: event) }
    }
    override var mouseDownCanMoveWindow: Bool { true }
}

// MARK: - App

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, WKScriptMessageHandler,
                         WKUIDelegate, WKNavigationDelegate, UNUserNotificationCenterDelegate {
    var window: NSWindow!
    var web: WKWebView!
    var strip: DragStrip!
    let store = Store()
    var badgeTimer: Timer?
    var timerEnd: Date?
    var timerPaused: Double?
    var titleObs: NSKeyValueObservation?
    let selfTest = ProcessInfo.processInfo.environment["PAPER_SELFTEST"]

    var webDir: URL { Bundle.main.resourceURL!.appendingPathComponent("web", isDirectory: true) }
    var titlebarHeight: CGFloat {
        guard let w = window, !w.styleMask.contains(.fullScreen) else { return 0 }
        return max(0, w.frame.height - w.contentLayoutRect.height)
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        buildMenu()
        buildWindow()
        UNUserNotificationCenter.current().delegate = self
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    // Make sure the last keystrokes reach the disk before quitting.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let web else { store.flush(); return .terminateNow }
        web.evaluateJavaScript("window.paper && window.paper.flush()") { [weak self] _, _ in
            Task { @MainActor in
                self?.store.flush()
                NSApp.reply(toApplicationShouldTerminate: true)
            }
        }
        return .terminateLater
    }

    // MARK: Window & web view

    func buildWindow() {
        let frame = NSRect(x: 0, y: 0, width: 1440, height: 920)
        window = NSWindow(contentRect: frame,
                          styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                          backing: .buffered, defer: false)
        window.title = "Paper Notebook"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.backgroundColor = NSColor(srgbRed: 0.11, green: 0.106, blue: 0.098, alpha: 1)
        window.minSize = NSSize(width: 640, height: 480)
        window.collectionBehavior = [.fullScreenPrimary]
        window.tabbingMode = .disallowed
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("PaperNotebookMainWindow")

        let config = WKWebViewConfiguration()
        let ucc = WKUserContentController()
        ucc.add(self, name: "paper")
        ucc.addUserScript(WKUserScript(source: bootstrapScript(), injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController = ucc
        config.websiteDataStore = selfTest != nil ? .nonPersistent() : .default()
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        if selfTest != nil || ProcessInfo.processInfo.environment["PAPER_DEVTOOLS"] != nil {
            config.preferences.setValue(true, forKey: "developerExtrasEnabled")
        }

        web = WKWebView(frame: window.contentView!.bounds, configuration: config)
        web.autoresizingMask = [.width, .height]
        web.uiDelegate = self
        web.navigationDelegate = self
        web.setValue(false, forKey: "drawsBackground")
        web.allowsMagnification = false
        window.contentView!.addSubview(web)

        strip = DragStrip(frame: NSRect(x: 0, y: window.contentView!.bounds.height - titlebarHeight,
                                        width: window.contentView!.bounds.width, height: titlebarHeight))
        strip.autoresizingMask = [.width, .minYMargin]
        window.contentView!.addSubview(strip)

        titleObs = web.observe(\.title, options: [.new]) { [weak self] wv, _ in
            Task { @MainActor in
                guard let self, let t = wv.title, !t.isEmpty else { return }
                self.window.title = t   // shows in the Window menu, Mission Control and the Dock
            }
        }

        web.loadFileURL(webDir.appendingPathComponent("index.html"), allowingReadAccessTo: webDir)
        window.makeKeyAndOrderFront(nil)
    }

    /// Runs before the page: restores notebooks from disk and mirrors every save back to disk.
    func bootstrapScript() -> String {
        var seedJSON = "null"
        if let seed = store.loadAll(),
           let data = try? JSONSerialization.data(withJSONObject: seed),
           let s = String(data: data, encoding: .utf8) { seedJSON = s }
        return """
        (function(){
          window.__INSET_TOP = \(Int(titlebarHeight.rounded()));
          const seed = \(seedJSON);
          const H = window.webkit.messageHandlers.paper;
          try {
            if (seed) {
              for (let i = localStorage.length - 1; i >= 0; i--) { const k = localStorage.key(i); if (k && k.startsWith('paper.') && !(k in seed)) localStorage.removeItem(k); }
              for (const k in seed) localStorage.setItem(k, seed[k]);
            } else {
              for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (k && k.startsWith('paper.')) H.postMessage({ type: 'store', key: k, value: localStorage.getItem(k) }); }
            }
          } catch (e) {}
          const set = Storage.prototype.setItem, rem = Storage.prototype.removeItem;
          Storage.prototype.setItem = function (k, v) { set.call(this, k, v); if (this === window.localStorage && String(k).startsWith('paper.')) H.postMessage({ type: 'store', key: String(k), value: String(v) }); };
          Storage.prototype.removeItem = function (k) { rem.call(this, k); if (this === window.localStorage && String(k).startsWith('paper.')) H.postMessage({ type: 'store', key: String(k), value: null }); };
          document.documentElement.classList.add('mac');
        })();
        """
    }

    func setInset() {
        let h = titlebarHeight
        strip.frame = NSRect(x: 0, y: window.contentView!.bounds.height - h, width: window.contentView!.bounds.width, height: h)
        strip.isHidden = h == 0
        web.evaluateJavaScript("window.paper && window.paper.setInsetTop(\(Int(h.rounded())))")
    }
    func windowDidEnterFullScreen(_ n: Notification) { setInset() }
    func windowDidExitFullScreen(_ n: Notification) { setInset() }
    func windowWillEnterFullScreen(_ n: Notification) {
        web.evaluateJavaScript("window.paper && window.paper.setInsetTop(0)")
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        if let selfTest { runSelfTest(selfTest) }
    }

    // Links (e.g. Help) open in the default browser, never inside the notebook.
    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        if let u = action.request.url, u.scheme == "http" || u.scheme == "https" {
            NSWorkspace.shared.open(u); decisionHandler(.cancel); return
        }
        decisionHandler(.allow)
    }

    // <input type=file> → native open panel (restore backup, upload fonts)
    func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
                 initiatedByFrame frame: WKFrameInfo,
                 completionHandler: @escaping @MainActor ([URL]?) -> Void) {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.canChooseDirectories = false
        panel.beginSheetModal(for: window) { r in completionHandler(r == .OK ? panel.urls : nil) }
    }

    // MARK: Messages from the page

    func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any], let type = body["type"] as? String else { return }
        switch type {
        case "store":
            if let key = body["key"] as? String { store.set(key, body["value"] as? String) }
        case "save":
            saveFile(name: body["name"] as? String ?? "notebook.txt", text: body["text"] as? String ?? "")
        case "print":
            printNotebook()
        case "fullscreen":
            window.toggleFullScreen(nil)
        case "haptic":
            NSHapticFeedbackManager.defaultPerformer.perform(.levelChange, performanceTime: .now)
        case "timer":
            updateTimer(end: body["end"] as? Double, paused: body["paused"] as? Double, done: body["done"] as? Bool ?? false)
        default: break
        }
    }

    func saveFile(name: String, text: String) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = name
        panel.canCreateDirectories = true
        panel.beginSheetModal(for: window) { r in
            guard r == .OK, let url = panel.url else { return }
            do { try text.write(to: url, atomically: true, encoding: .utf8) }
            catch { NSAlert(error: error).beginSheetModal(for: self.window) }
        }
    }

    @objc func printNotebook() {
        let info = NSPrintInfo.shared.copy() as! NSPrintInfo
        info.orientation = .landscape
        info.horizontalPagination = .fit
        info.verticalPagination = .fit
        let op = web.printOperation(with: info)
        op.view?.frame = web.bounds
        op.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
    }

    // MARK: Writing timer: notification + Dock badge

    func updateTimer(end: Double?, paused: Double?, done: Bool) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["writing-timer"])
        badgeTimer?.invalidate(); badgeTimer = nil
        timerPaused = paused
        timerEnd = end.map { Date(timeIntervalSince1970: $0 / 1000) }
        guard let endDate = timerEnd, !done else {
            NSApp.dockTile.badgeLabel = nil
            if done && !NSApp.isActive { NSApp.requestUserAttention(.informationalRequest) }
            return
        }
        refreshBadge()
        badgeTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            Task { @MainActor in self.refreshBadge() }
        }
        guard paused == nil else { return }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            let content = UNMutableNotificationContent()
            content.title = "Time’s up ✦"
            content.body = "Your writing session is complete. Well done."
            content.sound = .default
            let secs = max(1, endDate.timeIntervalSinceNow)
            let req = UNNotificationRequest(identifier: "writing-timer", content: content,
                                            trigger: UNTimeIntervalNotificationTrigger(timeInterval: secs, repeats: false))
            center.add(req)
        }
    }

    func refreshBadge() {
        if timerPaused != nil { NSApp.dockTile.badgeLabel = "⏸"; return }
        guard let end = timerEnd else { NSApp.dockTile.badgeLabel = nil; return }
        let left = end.timeIntervalSinceNow
        NSApp.dockTile.badgeLabel = left <= 0 ? nil : (left < 60 ? "<1m" : "\(Int((left / 60).rounded(.up)))m")
    }

    // While the app is in front the page shows its own toast and bell, so stay quiet.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                            withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([])
    }

    // MARK: Menu bar

    func js(_ code: String) {
        web?.evaluateJavaScript("window.paper && (\(code))")
        if !window.isVisible { window.makeKeyAndOrderFront(nil) }
    }
    @objc func menuJS(_ sender: NSMenuItem) { if let code = sender.representedObject as? String { js(code) } }
    @objc func openGitHub(_ sender: Any?) { NSWorkspace.shared.open(URL(string: "https://github.com/vasylhlodan/paper-notebook")!) }
    @objc func openShortcuts(_ sender: Any?) { NSWorkspace.shared.open(URL(string: "https://github.com/vasylhlodan/paper-notebook#%EF%B8%8F-keyboard-shortcuts")!) }
    @objc func showWindow(_ sender: Any?) { window.makeKeyAndOrderFront(nil) }
    @objc func about(_ sender: Any?) {
        let credits = NSAttributedString(
            string: "A realistic paper notebook — 3D page turning, handwriting fonts, covers, tags and a writing timer.\nFree & open source.",
            attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor])
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }

    func item(_ title: String, _ code: String, _ key: String = "", _ mods: NSEvent.ModifierFlags = [.command]) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: #selector(menuJS(_:)), keyEquivalent: key)
        i.keyEquivalentModifierMask = mods
        i.representedObject = code
        i.target = self
        return i
    }
    func sys(_ title: String, _ sel: Selector, _ key: String = "", _ mods: NSEvent.ModifierFlags = [.command]) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: sel, keyEquivalent: key)
        i.keyEquivalentModifierMask = mods
        return i
    }
    func menu(_ title: String, _ items: [NSMenuItem]) -> NSMenuItem {
        let m = NSMenu(title: title)
        items.forEach { m.addItem($0) }
        let top = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        top.submenu = m
        return top
    }

    func buildMenu() {
        let main = NSMenu()
        let name = "Paper Notebook"

        let aboutItem = NSMenuItem(title: "About \(name)", action: #selector(about(_:)), keyEquivalent: ""); aboutItem.target = self
        let services = NSMenuItem(title: "Services", action: nil, keyEquivalent: ""); services.submenu = NSMenu(); NSApp.servicesMenu = services.submenu
        main.addItem(menu(name, [
            aboutItem, .separator(),
            item("Settings…", "window.paper.style()", ","), .separator(),
            services, .separator(),
            sys("Hide \(name)", #selector(NSApplication.hide(_:)), "h"),
            sys("Hide Others", #selector(NSApplication.hideOtherApplications(_:)), "h", [.command, .option]),
            sys("Show All", #selector(NSApplication.unhideAllApplications(_:))), .separator(),
            sys("Quit \(name)", #selector(NSApplication.terminate(_:)), "q"),
        ]))

        main.addItem(menu("File", [
            item("New Notebook", "window.paper.newNotebook()", "n"),
            item("All Notebooks…", "window.paper.library()", "n", [.command, .shift]),
            item("Open / Close Cover", "window.paper.cover()", "w", [.command, .shift]), .separator(),
            item("Upload Font…", "window.paper.uploadFont()"),
            item("Export as Markdown…", "window.paper.exportMd()", "e", [.command, .shift]),
            item("Back Up Notebook…", "window.paper.backup()", "s", [.command, .option]),
            item("Restore from Backup…", "window.paper.restore()"), .separator(),
            item("Tear Out These Pages", "window.paper.tearOut()"), .separator(),
            { let i = NSMenuItem(title: "Print…", action: #selector(printNotebook), keyEquivalent: "p"); i.target = self; return i }(),
            sys("Close Window", #selector(NSWindow.performClose(_:)), "w"),
        ]))

        // A real Edit menu is what makes ⌘C/⌘V/⌘Z work in text — and macOS adds Dictation & Emoji to it.
        main.addItem(menu("Edit", [
            sys("Undo", Selector(("undo:")), "z"),
            sys("Redo", Selector(("redo:")), "z", [.command, .shift]), .separator(),
            sys("Cut", #selector(NSText.cut(_:)), "x"),
            sys("Copy", #selector(NSText.copy(_:)), "c"),
            sys("Paste", #selector(NSText.paste(_:)), "v"),
            sys("Paste and Match Style", #selector(NSTextView.pasteAsPlainText(_:)), "v", [.command, .option, .shift]),
            sys("Select All", #selector(NSText.selectAll(_:)), "a"), .separator(),
            item("Find…", "window.paper.search()", "f"),
            item("Find Tags…", "window.paper.search('#')", "f", [.command, .shift]),
        ]))

        main.addItem(menu("View", [
            item("Book View", "window.paper.view('book')", "1"),
            item("Scroll View", "window.paper.view('scroll')", "2"), .separator(),
            item("Desk Lamp", "window.paper.lamp()", "l"),
            item("Page Sounds", "window.paper.sound()"),
            item("Fonts, Paper & Covers…", "window.paper.style()", "s", [.command, .shift]), .separator(),
            sys("Enter Full Screen", #selector(NSWindow.toggleFullScreen(_:)), "f", [.command, .control]),
        ]))

        main.addItem(menu("Go", [
            item("Next Page", "window.paper.next()", "]"),
            item("Previous Page", "window.paper.prev()", "["),
            item("First Page", "window.paper.first()", "[", [.command, .shift]), .separator(),
            item("Today’s Page", "window.paper.today()", "t"),
            item("Bookmark This Spread", "window.paper.bookmark()", "d"),
            item("Add Index Tab", "window.paper.tab()", "d", [.command, .shift]),
        ]))

        let timerMenu = [5, 10, 15, 20, 25, 30, 45, 60].map { m -> NSMenuItem in
            item(m == 30 ? "30 Minutes — Morning Pages" : m == 25 ? "25 Minutes — Pomodoro" : "\(m) Minutes", "window.paper.timer(\(m))")
        }
        main.addItem(menu("Write", [
            item("Type", "window.paper.tool('type')", "1", [.command, .option]),
            item("Pen", "window.paper.tool('pen')", "2", [.command, .option]),
            item("Highlighter", "window.paper.tool('hl')", "3", [.command, .option]),
            item("Eraser", "window.paper.tool('eraser')", "4", [.command, .option]), .separator(),
            menu("Writing Timer", timerMenu + [.separator(),
                item("Custom…", "window.paper.timer()", "t", [.command, .option]),
                item("Stop Timer", "window.paper.stopTimer()", ".", [.command, .option])]),
        ]))

        let windowMenu = menu("Window", [
            sys("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"),
            sys("Zoom", #selector(NSWindow.performZoom(_:))), .separator(),
            { let i = NSMenuItem(title: "Paper Notebook", action: #selector(showWindow(_:)), keyEquivalent: "0"); i.target = self; return i }(),
            sys("Bring All to Front", #selector(NSApplication.arrangeInFront(_:))),
        ])
        main.addItem(windowMenu)
        NSApp.windowsMenu = windowMenu.submenu

        let gh = NSMenuItem(title: "Paper Notebook on GitHub", action: #selector(openGitHub(_:)), keyEquivalent: ""); gh.target = self
        let ks = NSMenuItem(title: "Keyboard Shortcuts", action: #selector(openShortcuts(_:)), keyEquivalent: "/"); ks.target = self
        let help = menu("Help", [ks, gh])
        main.addItem(help)
        NSApp.helpMenu = help.submenu

        NSApp.mainMenu = main
    }

    // MARK: Self-test (PAPER_SELFTEST=/path/to/out) — used by build.sh --test

    func runSelfTest(_ out: String) {
        let probe = """
        (async () => {
          await document.fonts.ready;
          await new Promise(r => setTimeout(r, 1500));
          const r = {};
          r.bridge = typeof window.paper === 'object';
          r.mac = document.documentElement.classList.contains('mac');
          r.inset = getComputedStyle(document.documentElement).getPropertyValue('--inset-top').trim();
          r.fontsLoaded = [...document.fonts].filter(f => f.status === 'loaded').map(f => f.family).filter((v, i, a) => a.indexOf(v) === i).slice(0, 30);
          r.googleLinks = document.querySelectorAll('link[href*="googleapis"]').length;
          r.storageKeys = Object.keys(localStorage).filter(k => k.startsWith('paper.'));
          try { await new Promise((res, rej) => { const q = indexedDB.open('selftest', 1); q.onsuccess = res; q.onerror = () => rej(q.error); }); r.indexedDB = 'ok'; } catch (e) { r.indexedDB = 'fail: ' + e; }
          r.closed = document.body.classList.contains('closed');
          r.title = document.title;
          return JSON.stringify(r);
        })()
        """
        web.callAsyncJavaScript("return await " + probe, arguments: [:], in: nil, in: .page) { result in
            Task { @MainActor in
                var text = "error"
                if case .success(let v) = result { text = (v as? String) ?? "\(String(describing: v))" }
                if case .failure(let e) = result { text = "JS failure: \(e)" }
                try? text.write(toFile: out + ".json", atomically: true, encoding: .utf8)
                let cfg = WKSnapshotConfiguration()
                self.web.takeSnapshot(with: cfg) { img, _ in
                    Task { @MainActor in
                        if let img, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
                           let png = rep.representation(using: .png, properties: [:]) {
                            try? png.write(to: URL(fileURLWithPath: out + ".png"))
                        }
                        if ProcessInfo.processInfo.environment["PAPER_SELFTEST_STAY"] == nil { NSApp.terminate(nil) }
                    }
                }
            }
        }
    }
}

// MARK: - Entry point

let app = NSApplication.shared
let delegate = MainActor.assumeIsolated { AppDelegate() }
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
