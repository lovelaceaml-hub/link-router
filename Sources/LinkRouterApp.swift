import SwiftUI
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSAppleEventManager.shared().setEventHandler(
            self,
            andSelector: #selector(handleGetURLEvent(_:withReplyEvent:)),
            forEventClass: AEEventClass(kInternetEventClass),
            andEventID: AEEventID(kAEGetURL)
        )
    }
    
    @objc func handleGetURLEvent(_ event: NSAppleEventDescriptor, withReplyEvent replyEvent: NSAppleEventDescriptor) {
        guard let urlString = event.paramDescriptor(forKeyword: keyDirectObject)?.stringValue,
              let url = URL(string: urlString) else { return }
        
        let sourceInfo = SourceDetector.captureCurrentSender()
        let incoming = IncomingLink(url: url, sourceBundleID: sourceInfo.bundleIdentifier)
        
        DispatchQueue.main.async {
            RouterEngine.shared.handleIncomingLink(incoming)
        }
    }
}

@main
struct LinkRouterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var router = RouterEngine.shared
    @State private var pickerWindow: NSWindow? = nil
    
    var body: some Scene {
        MenuBarExtra("LinkRouter", systemImage: "arrow.triangle.branch") {
            Button("Open Settings...") {
                openSettingsWindow()
            }
            .keyboardShortcut(",", modifiers: .command)
            
            Divider()
            
            Button("Primary: \(browserName(bundleID: router.primaryBrowserBundleID))") {}
                .disabled(true)
            
            Button("Alternative: \(browserName(bundleID: router.alternativeBrowserBundleID))") {}
                .disabled(true)
            
            Divider()
            
            Button("Quit LinkRouter") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q", modifiers: .command)
        }
        
        Settings {
            SettingsView()
        }
    }
    
    private func browserName(bundleID: String) -> String {
        if let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID),
           let bundle = Bundle(url: appURL) {
            return (bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
                ?? (bundle.object(forInfoDictionaryKey: "CFBundleName") as? String)
                ?? appURL.deletingPathExtension().lastPathComponent
        }
        return bundleID
    }
    
    private func openSettingsWindow() {
        if #available(macOS 13.0, *) {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        } else {
            NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
        }
    }
}
