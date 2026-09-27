import AppKit

// LinkRouter: receives every link you click (as your default browser), opens it in your
// default Chrome profile, or shows a picker when you hold Option or Fn while clicking.
@main
final class LinkRouter: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static func main() {
        let app = NSApplication.shared
        let delegate = LinkRouter()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    var config = ConfigStore.load()
    var statusItem: NSStatusItem!

    func applicationWillFinishLaunching(_ note: Notification) {
        // Must be registered before launch finishes so the link that launched us is not lost.
        NSAppleEventManager.shared().setEventHandler(
            self, andSelector: #selector(handleURL(_:reply:)),
            forEventClass: AEEventClass(kInternetEventClass), andEventID: AEEventID(kAEGetURL))
    }

    func applicationDidFinishLaunching(_ note: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.autosaveName = "LinkRouter.Main"
        statusItem.button?.image = NSImage(systemSymbolName: "arrow.triangle.branch", accessibilityDescription: "LinkRouter")
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu
        NSLog("LinkRouter: started, %d Chrome profiles found", ChromeProfiles.all().count)
    }

    // MARK: Incoming links

    @objc func handleURL(_ event: NSAppleEventDescriptor, reply: NSAppleEventDescriptor) {
        guard let text = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue,
              var url = URL(string: text) else { return }
        // Read the keys now, while they are still held from the click.
        let keys = NSEvent.modifierFlags
        config = ConfigStore.load()
        if config.removeTrackingParameters { url = Router.clean(url) }
        if keys.contains(.option) || keys.contains(.function) {
            DispatchQueue.main.async { self.showPicker(for: url) }
        } else {
            Browsers.open(url, with: Router.target(for: url, config: config))
        }
    }

    // MARK: Picker

    var pickerURL: URL?

    func showPicker(for url: URL) {
        pickerURL = url
        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.addItem(NSMenuItem.sectionHeader(title: "Open \(url.host ?? url.absoluteString) in"))
        for (i, choice) in Browsers.choices(config: config).enumerated() {
            let item = choiceItem(choice, action: #selector(pickerChose(_:)))
            if i < 9 { item.keyEquivalent = "\(i + 1)"; item.keyEquivalentModifierMask = [] }
            if choice.target == Router.target(for: url, config: config) { item.state = .on }
            menu.addItem(item)
        }
        menu.addItem(.separator())
        let copy = NSMenuItem(title: "Copy Link", action: #selector(copyLink), keyEquivalent: "c")
        copy.keyEquivalentModifierMask = []
        copy.target = self
        menu.addItem(copy)
        NSApp.activate(ignoringOtherApps: true)
        menu.popUp(positioning: menu.items[1], at: NSEvent.mouseLocation, in: nil)
    }

    func choiceItem(_ choice: Choice, action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: choice.title, action: action, keyEquivalent: "")
        item.target = self
        item.image = choice.icon
        item.representedObject = choice.target.bundleID + "|" + (choice.target.profile ?? "")
        if let detail = choice.detail {
            let title = NSMutableAttributedString(string: "\(choice.title)  ", attributes: [.font: NSFont.menuFont(ofSize: 0)])
            title.append(NSAttributedString(string: detail, attributes: [
                .font: NSFont.menuFont(ofSize: NSFont.smallSystemFontSize),
                .foregroundColor: NSColor.secondaryLabelColor]))
            item.attributedTitle = title
        }
        return item
    }

    func target(from item: NSMenuItem) -> Target? {
        guard let raw = item.representedObject as? String else { return nil }
        let parts = raw.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
        return Target(bundleID: parts[0], profile: parts.count > 1 && !parts[1].isEmpty ? parts[1] : nil)
    }

    @objc func pickerChose(_ sender: NSMenuItem) {
        guard let url = pickerURL, let target = target(from: sender) else { return }
        Browsers.open(url, with: target)
    }

    @objc func copyLink() {
        guard let url = pickerURL else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(url.absoluteString, forType: .string)
    }

    // MARK: Menu bar menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        config = ConfigStore.load()
        menu.removeAllItems()

        if !isDefaultBrowser() {
            let make = NSMenuItem(title: "Make LinkRouter your default browser…", action: #selector(makeDefault), keyEquivalent: "")
            make.target = self
            menu.addItem(make)
            menu.addItem(.separator())
        }

        let defaults = NSMenu()
        for choice in Browsers.choices(config: config) {
            let item = choiceItem(choice, action: #selector(setDefault(_:)))
            item.state = choice.target == config.defaultTarget ? .on : .off
            defaults.addItem(item)
        }
        let defaultsItem = NSMenuItem(title: "Links open in", action: nil, keyEquivalent: "")
        defaultsItem.submenu = defaults
        menu.addItem(defaultsItem)

        let copied = NSMenuItem(title: "Open Copied Link In…", action: #selector(openCopied), keyEquivalent: "")
        copied.target = self
        copied.isEnabled = copiedURL() != nil
        menu.addItem(copied)

        let clean = NSMenuItem(title: "Remove Tracking From Links", action: #selector(toggleClean), keyEquivalent: "")
        clean.target = self
        clean.state = config.removeTrackingParameters ? .on : .off
        menu.addItem(clean)

        menu.addItem(.separator())
        let tip = NSMenuItem(title: "Hold ⌥ Option or Fn while clicking a link to choose", action: nil, keyEquivalent: "")
        tip.isEnabled = false
        menu.addItem(tip)
        let rules = NSMenuItem(title: "Edit Rules…", action: #selector(editRules), keyEquivalent: "")
        rules.target = self
        menu.addItem(rules)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit LinkRouter", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
    }

    @objc func setDefault(_ sender: NSMenuItem) {
        guard let target = target(from: sender) else { return }
        config.defaultTarget = target
        ConfigStore.save(config)
    }

    @objc func toggleClean() {
        config.removeTrackingParameters.toggle()
        ConfigStore.save(config)
    }

    func copiedURL() -> URL? {
        guard let text = NSPasteboard.general.string(forType: .string)?.trimmingCharacters(in: .whitespacesAndNewlines),
              let url = URL(string: text), ["http", "https"].contains(url.scheme?.lowercased() ?? "") else { return nil }
        return url
    }

    @objc func openCopied() {
        guard var url = copiedURL() else { return }
        if config.removeTrackingParameters { url = Router.clean(url) }
        // Wait for the menu bar menu to close before showing the picker.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { self.showPicker(for: url) }
    }

    @objc func editRules() {
        NSWorkspace.shared.open([ConfigStore.url], withApplicationAt: URL(fileURLWithPath: "/System/Applications/TextEdit.app"),
                                configuration: NSWorkspace.OpenConfiguration())
    }

    func isDefaultBrowser() -> Bool {
        NSWorkspace.shared.urlForApplication(toOpen: URL(string: "https://example.com")!)?.standardizedFileURL
            == Bundle.main.bundleURL.standardizedFileURL
    }

    @objc func makeDefault() {
        // macOS asks you to confirm each change.
        NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpenURLsWithScheme: "http") { _ in
            NSWorkspace.shared.setDefaultApplication(at: Bundle.main.bundleURL, toOpenURLsWithScheme: "https") { _ in }
        }
    }
}
