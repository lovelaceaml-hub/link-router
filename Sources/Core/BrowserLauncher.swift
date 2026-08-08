import AppKit
import ServiceManagement

public final class BrowserLauncher {
    public static let shared = BrowserLauncher()
    
    public init() {}
    
    public func installedBrowsers() -> [BrowserInfo] {
        guard let probe = URL(string: "https://example.com") else { return [] }
        let appURLs = NSWorkspace.shared.urlsForApplications(toOpen: probe)
        
        var results: [BrowserInfo] = []
        let selfBundleID = Bundle.main.bundleIdentifier ?? ""
        
        for url in appURLs {
            if let bundle = Bundle(url: url),
               let bundleID = bundle.bundleIdentifier,
               bundleID != selfBundleID {
                let name = (bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)
                    ?? (bundle.object(forInfoDictionaryKey: "CFBundleName") as? String)
                    ?? url.deletingPathExtension().lastPathComponent
                
                results.append(BrowserInfo(
                    bundleIdentifier: bundleID,
                    displayName: name,
                    appURL: url
                ))
            }
        }
        
        return results.sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
    }
    
    public func open(
        url: URL,
        bundleIdentifier: String,
        profileID: String? = nil,
        openInNewWindow: Bool = false
    ) {
        guard let appURL = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier) else {
            // Fallback to default open
            NSWorkspace.shared.open(url)
            return
        }
        
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        
        var arguments: [String] = []
        if let profile = profileID, !profile.isEmpty {
            arguments.append("--profile-directory=\(profile)")
        }
        if openInNewWindow {
            arguments.append("--new-window")
        }
        if !arguments.isEmpty {
            config.arguments = arguments
        }
        
        NSWorkspace.shared.open([url], withApplicationAt: appURL, configuration: config) { _, error in
            if let error = error {
                print("Failed to open URL \(url) with \(bundleIdentifier): \(error)")
            }
        }
    }
    
    public func isDefaultBrowser() -> Bool {
        guard let probe = URL(string: "https://example.com"),
              let defaultAppURL = NSWorkspace.shared.urlForApplication(toOpen: probe),
              let defaultBundleID = Bundle(url: defaultAppURL)?.bundleIdentifier else {
            return false
        }
        return defaultBundleID == Bundle.main.bundleIdentifier
    }
    
    public func setAsDefaultBrowser(completion: @escaping (Bool) -> Void) {
        guard let bundleURL = Bundle.main.bundleURL as URL? else {
            completion(false)
            return
        }
        
        let workspace = NSWorkspace.shared
        workspace.setDefaultApplication(at: bundleURL, toOpenURLsWithScheme: "https") { error in
            if error == nil {
                workspace.setDefaultApplication(at: bundleURL, toOpenURLsWithScheme: "http") { err in
                    completion(err == nil)
                }
            } else {
                completion(false)
            }
        }
    }
}
