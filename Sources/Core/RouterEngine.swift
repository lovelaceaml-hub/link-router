import Foundation
import AppKit
import Combine

public final class RouterEngine: ObservableObject {
    public static let shared = RouterEngine()
    
    @Published public var primaryBrowserBundleID: String = "com.apple.Safari"
    @Published public var alternativeBrowserBundleID: String = "com.google.Chrome"
    @Published public var enableTrackingParameterRemoval: Bool = true
    @Published public var rules: [Rule] = []
    @Published public var history: [RouteRecord] = []
    @Published public var pendingPromptLink: IncomingLink? = nil
    
    private let trackingCleaner = TrackingCleaner.shared
    private let ruleEngine = RuleEngine()
    private let launcher = BrowserLauncher.shared
    
    private let historyMaxCount = 100
    private let userDefaultsKey = "LinkRouterSettings_v1"
    
    public init() {
        loadSettings()
    }
    
    public func handleIncomingLink(_ link: IncomingLink) {
        var targetURL = link.url
        
        if enableTrackingParameterRemoval {
            targetURL = trackingCleaner.clean(url: targetURL)
        }
        
        // Check Modifier keys (e.g. Fn / Option key override for Alternative Browser)
        if link.isAlternativeOverride || NSEvent.modifierFlags.contains(.function) || NSEvent.modifierFlags.contains(.option) {
            dispatchToDestination(.alternativeBrowser, url: targetURL, originalURL: link.url, sourceApp: link.sourceBundleID, ruleName: "Modifier Override (Fn/Option)")
            return
        }
        
        // Evaluate Rules
        ruleEngine.rules = self.rules
        if let matchedRule = ruleEngine.evaluate(url: targetURL, sourceBundleID: link.sourceBundleID) {
            dispatchToDestination(matchedRule.destination, url: targetURL, originalURL: link.url, sourceApp: link.sourceBundleID, ruleName: matchedRule.name, openInNewWindow: matchedRule.openInNewWindow)
            return
        }
        
        // Fallback to Primary Browser
        dispatchToDestination(.primaryBrowser, url: targetURL, originalURL: link.url, sourceApp: link.sourceBundleID, ruleName: "Default Primary Browser")
    }
    
    public func dispatchToDestination(
        _ destination: Destination,
        url: URL,
        originalURL: URL,
        sourceApp: String?,
        ruleName: String?,
        openInNewWindow: Bool = false
    ) {
        var desc = ""
        
        switch destination {
        case .primaryBrowser:
            desc = "Primary Browser (\(primaryBrowserBundleID))"
            launcher.open(url: url, bundleIdentifier: primaryBrowserBundleID, openInNewWindow: openInNewWindow)
            
        case .alternativeBrowser:
            desc = "Alternative Browser (\(alternativeBrowserBundleID))"
            launcher.open(url: url, bundleIdentifier: alternativeBrowserBundleID, openInNewWindow: openInNewWindow)
            
        case .prompt:
            desc = "Interactive Picker Prompt"
            DispatchQueue.main.async {
                self.pendingPromptLink = IncomingLink(url: url, sourceBundleID: sourceApp)
            }
            
        case .browser(let bundleID, let profileID):
            desc = "Browser (\(bundleID)\(profileID != nil ? " - Profile: \(profileID!)" : ""))"
            launcher.open(url: url, bundleIdentifier: bundleID, profileID: profileID, openInNewWindow: openInNewWindow)
            
        case .application(let bundleID):
            desc = "Native App (\(bundleID))"
            launcher.open(url: url, bundleIdentifier: bundleID, openInNewWindow: openInNewWindow)
        }
        
        recordHistory(originalURL: originalURL.absoluteString, finalURL: url.absoluteString, sourceApp: sourceApp, ruleName: ruleName, destinationDescription: desc)
    }
    
    private func recordHistory(originalURL: String, finalURL: String, sourceApp: String?, ruleName: String?, destinationDescription: String) {
        let record = RouteRecord(
            originalURL: originalURL,
            finalURL: finalURL,
            sourceApp: sourceApp,
            matchedRuleName: ruleName,
            destinationDescription: destinationDescription
        )
        DispatchQueue.main.async {
            self.history.insert(record, at: 0)
            if self.history.count > self.historyMaxCount {
                self.history = Array(self.history.prefix(self.historyMaxCount))
            }
        }
    }
    
    public func saveSettings() {
        let data: [String: Any] = [
            "primaryBrowserBundleID": primaryBrowserBundleID,
            "alternativeBrowserBundleID": alternativeBrowserBundleID,
            "enableTrackingParameterRemoval": enableTrackingParameterRemoval
        ]
        UserDefaults.standard.set(data, forKey: userDefaultsKey)
        
        if let encodedRules = try? JSONEncoder().encode(rules) {
            UserDefaults.standard.set(encodedRules, forKey: userDefaultsKey + "_rules")
        }
    }
    
    private func loadSettings() {
        if let data = UserDefaults.standard.dictionary(forKey: userDefaultsKey) {
            if let primary = data["primaryBrowserBundleID"] as? String { primaryBrowserBundleID = primary }
            if let alternative = data["alternativeBrowserBundleID"] as? String { alternativeBrowserBundleID = alternative }
            if let tracking = data["enableTrackingParameterRemoval"] as? Bool { enableTrackingParameterRemoval = tracking }
        } else {
            // Pick installed browsers automatically if possible
            let installed = launcher.installedBrowsers()
            if let safari = installed.first(where: { $0.bundleIdentifier == "com.apple.Safari" }) {
                primaryBrowserBundleID = safari.bundleIdentifier
            } else if let first = installed.first {
                primaryBrowserBundleID = first.bundleIdentifier
            }
            
            if let chrome = installed.first(where: { $0.bundleIdentifier == "com.google.Chrome" }) {
                alternativeBrowserBundleID = chrome.bundleIdentifier
            } else if let second = installed.dropFirst().first {
                alternativeBrowserBundleID = second.bundleIdentifier
            }
        }
        
        if let rulesData = UserDefaults.standard.data(forKey: userDefaultsKey + "_rules"),
           let decoded = try? JSONDecoder().decode([Rule].self, from: rulesData) {
            self.rules = decoded
        } else {
            // Default sample rules
            self.rules = [
                Rule(
                    name: "Slack Links -> Alternative Browser",
                    isEnabled: false,
                    sourceBundleIDs: ["com.tinyspeck.slackmacgap"],
                    destination: .alternativeBrowser
                ),
                Rule(
                    name: "Figma App",
                    isEnabled: true,
                    urlMatchers: [.domainAndSubdomains("figma.com")],
                    destination: .application(bundleID: "com.figma.Desktop")
                ),
                Rule(
                    name: "Zoom Links",
                    isEnabled: true,
                    urlMatchers: [.domainAndSubdomains("zoom.us")],
                    destination: .application(bundleID: "us.zoom.xos")
                )
            ]
        }
    }
}
