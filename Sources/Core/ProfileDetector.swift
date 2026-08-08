import Foundation

public struct BrowserProfile: Identifiable, Hashable, Codable {
    public var id: String { "\(browserBundleID)::\(directoryName)" }
    public let browserBundleID: String
    public let directoryName: String // e.g. "Default", "Profile 1"
    public let displayName: String   // e.g. "Work", "Personal"
    
    public init(browserBundleID: String, directoryName: String, displayName: String) {
        self.browserBundleID = browserBundleID
        self.directoryName = directoryName
        self.displayName = displayName
    }
}

public final class ProfileDetector {
    public static let shared = ProfileDetector()
    
    public init() {}
    
    public func detectProfiles(for bundleID: String) -> [BrowserProfile] {
        let fileManager = FileManager.default
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        
        var profileDirURL: URL? = nil
        
        if bundleID == "com.google.Chrome" {
            profileDirURL = appSupport?.appendingPathComponent("Google/Chrome")
        } else if bundleID == "com.brave.Browser" {
            profileDirURL = appSupport?.appendingPathComponent("BraveSoftware/Brave-Browser")
        } else if bundleID == "com.google.Chrome.canary" {
            profileDirURL = appSupport?.appendingPathComponent("Google/Chrome Canary")
        }
        
        guard let baseURL = profileDirURL, fileManager.fileExists(atPath: baseURL.path) else {
            return []
        }
        
        var profiles: [BrowserProfile] = []
        
        // Always check Default
        let defaultDir = baseURL.appendingPathComponent("Default")
        if fileManager.fileExists(atPath: defaultDir.path) {
            let name = parseProfileName(profileDir: defaultDir) ?? "Default Profile"
            profiles.append(BrowserProfile(browserBundleID: bundleID, directoryName: "Default", displayName: name))
        }
        
        // Scan Profile 1..99
        if let contents = try? fileManager.contentsOfDirectory(at: baseURL, includingPropertiesForKeys: nil) {
            for dir in contents where dir.lastPathComponent.hasPrefix("Profile ") {
                let dirName = dir.lastPathComponent
                let name = parseProfileName(profileDir: dir) ?? dirName
                profiles.append(BrowserProfile(browserBundleID: bundleID, directoryName: dirName, displayName: name))
            }
        }
        
        return profiles
    }
    
    private func parseProfileName(profileDir: URL) -> String? {
        let preferencesURL = profileDir.appendingPathComponent("Preferences")
        guard let data = try? Data(contentsOf: preferencesURL),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let profile = json["profile"] as? [String: Any],
              let name = profile["name"] as? String, !name.isEmpty else {
            return nil
        }
        return name
    }
}
