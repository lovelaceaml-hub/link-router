import SwiftUI
import AppKit

public struct SettingsView: View {
    @ObservedObject var router = RouterEngine.shared
    @ObservedObject var launchManager = LaunchAtLoginManager.shared
    
    @State private var installedBrowsers: [BrowserInfo] = []
    @State private var availableProfiles: [BrowserProfile] = []
    @State private var isDefault: Bool = false
    
    @State private var newRuleName: String = ""
    @State private var newRulePattern: String = ""
    @State private var selectedTargetBrowserID: String = "com.apple.Safari"
    @State private var selectedProfileID: String = ""
    
    public init() {}
    
    public var body: some View {
        TabView {
            // General & Browsers Tab
            VStack(alignment: .leading, spacing: 20) {
                GroupBox(label: Label("System Integration", systemImage: "gearshape")) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(isDefault ? "LinkRouter is your default browser" : "LinkRouter is not set as default browser")
                                .fontWeight(.medium)
                            Spacer()
                            Button(isDefault ? "Default Active" : "Set as Default Browser") {
                                BrowserLauncher.shared.setAsDefaultBrowser { success in
                                    isDefault = success
                                }
                            }
                            .disabled(isDefault)
                        }
                        
                        Toggle("Launch at Login (Start LinkRouter when logging into Mac)", isOn: Binding(
                            get: { launchManager.isEnabled },
                            set: { launchManager.setEnabled($0) }
                        ))
                    }
                    .padding(8)
                }
                
                GroupBox(label: Label("Browser Configuration", systemImage: "macwindow")) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Primary Browser:")
                                .frame(width: 140, alignment: .leading)
                            Picker("", selection: $router.primaryBrowserBundleID) {
                                ForEach(installedBrowsers) { browser in
                                    Text(browser.displayName).tag(browser.bundleIdentifier)
                                }
                            }
                            .pickerStyle(.menu)
                            .onChange(of: router.primaryBrowserBundleID) { _ in router.saveSettings() }
                        }
                        
                        HStack {
                            Text("Alternative Browser:")
                                .frame(width: 140, alignment: .leading)
                            Picker("", selection: $router.alternativeBrowserBundleID) {
                                ForEach(installedBrowsers) { browser in
                                    Text(browser.displayName).tag(browser.bundleIdentifier)
                                }
                            }
                            .pickerStyle(.menu)
                            .onChange(of: router.alternativeBrowserBundleID) { _ in router.saveSettings() }
                        }
                        
                        Text("Tip: Hold the Fn or Option key while clicking any link to send it to your Alternative Browser.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(8)
                }
                
                GroupBox(label: Label("URL Hygiene", systemImage: "sparkles")) {
                    Toggle("Strip 200+ tracking parameters (utm_*, gclid, fbclid, etc.)", isOn: $router.enableTrackingParameterRemoval)
                        .onChange(of: router.enableTrackingParameterRemoval) { _ in router.saveSettings() }
                        .padding(8)
                }
                
                Spacer()
            }
            .padding(20)
            .tabItem {
                Label("General", systemImage: "gearshape")
            }
            
            // Rules & Profiles Tab
            VStack(alignment: .leading, spacing: 16) {
                Text("Routing Rules")
                    .font(.headline)
                Text("Rules are evaluated top-to-bottom. The first matching rule determines the destination.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                List {
                    ForEach($router.rules) { $rule in
                        HStack {
                            Toggle("", isOn: $rule.isEnabled)
                                .onChange(of: rule.isEnabled) { _ in router.saveSettings() }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(rule.name)
                                    .fontWeight(.medium)
                                Text("Destination: \(destinationLabel(rule.destination))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .onDelete { indexSet in
                        router.rules.remove(atOffsets: indexSet)
                        router.saveSettings()
                    }
                }
                .frame(minHeight: 180)
                
                GroupBox(label: Text("Add Custom Rule with Profile Support")) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            TextField("Rule Name (e.g. Work Slack)", text: $newRuleName)
                            TextField("Domain (e.g. company.com)", text: $newRulePattern)
                        }
                        
                        HStack {
                            Picker("Target Browser:", selection: $selectedTargetBrowserID) {
                                ForEach(installedBrowsers) { browser in
                                    Text(browser.displayName).tag(browser.bundleIdentifier)
                                }
                            }
                            .onChange(of: selectedTargetBrowserID) { newBundleID in
                                availableProfiles = ProfileDetector.shared.detectProfiles(for: newBundleID)
                                selectedProfileID = availableProfiles.first?.directoryName ?? ""
                            }
                            
                            if !availableProfiles.isEmpty {
                                Picker("Profile:", selection: $selectedProfileID) {
                                    ForEach(availableProfiles) { prof in
                                        Text(prof.displayName).tag(prof.directoryName)
                                    }
                                }
                            }
                            
                            Spacer()
                            
                            Button("Add Rule") {
                                guard !newRuleName.isEmpty && !newRulePattern.isEmpty else { return }
                                
                                let dest: Destination
                                if !selectedProfileID.isEmpty {
                                    dest = .browser(bundleID: selectedTargetBrowserID, profileID: selectedProfileID)
                                } else {
                                    dest = .browser(bundleID: selectedTargetBrowserID, profileID: nil)
                                }
                                
                                let newRule = Rule(
                                    name: newRuleName,
                                    isEnabled: true,
                                    urlMatchers: [.domainAndSubdomains(newRulePattern)],
                                    destination: dest
                                )
                                router.rules.append(newRule)
                                router.saveSettings()
                                
                                newRuleName = ""
                                newRulePattern = ""
                            }
                        }
                    }
                    .padding(8)
                }
            }
            .padding(20)
            .tabItem {
                Label("Rules & Profiles", systemImage: "arrow.triangle.branch")
            }
            
            // Native Apps Tab
            VStack(alignment: .leading, spacing: 16) {
                Text("Native Desktop App Handlers")
                    .font(.headline)
                Text("Web links matching these domains automatically launch their native Mac desktop apps.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                List(NativeAppMappings.defaultMappings) { map in
                    HStack {
                        Image(systemName: "app.fill")
                            .foregroundColor(.blue)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(map.name)
                                .fontWeight(.medium)
                            Text("Domain: \(map.hostPattern)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("App: \(map.targetBundleID)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(20)
            .tabItem {
                Label("Native Apps", systemImage: "app.badge")
            }
            
            // History & Logs Tab
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Recent Route History (Last 100)")
                        .font(.headline)
                    Spacer()
                    Button("Clear History") {
                        router.history.removeAll()
                    }
                }
                
                List(router.history) { record in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(record.destinationDescription)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.blue)
                            Spacer()
                            Text(record.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                        Text(record.finalURL)
                            .font(.caption)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        if let source = record.sourceApp {
                            Text("From: \(source)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .padding(20)
            .tabItem {
                Label("History & Logs", systemImage: "clock")
            }
        }
        .frame(width: 620, height: 520)
        .onAppear {
            installedBrowsers = BrowserLauncher.shared.installedBrowsers()
            isDefault = BrowserLauncher.shared.isDefaultBrowser()
            if let first = installedBrowsers.first {
                selectedTargetBrowserID = first.bundleIdentifier
                availableProfiles = ProfileDetector.shared.detectProfiles(for: first.bundleIdentifier)
                selectedProfileID = availableProfiles.first?.directoryName ?? ""
            }
        }
    }
    
    private func destinationLabel(_ destination: Destination) -> String {
        switch destination {
        case .primaryBrowser: return "Primary Browser"
        case .alternativeBrowser: return "Alternative Browser"
        case .prompt: return "Interactive Picker"
        case .browser(let b, let p): return "Browser: \(b)\(p != nil ? " (\(p!))" : "")"
        case .application(let app): return "Native App: \(app)"
        }
    }
}
