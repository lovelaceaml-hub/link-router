import Foundation

public struct AppSchemeMapping: Codable, Identifiable, Hashable {
    public var id: UUID
    public var name: String
    public var hostPattern: String
    public var targetBundleID: String
    public var schemePrefix: String? // e.g. "notion://"
    
    public init(id: UUID = UUID(), name: String, hostPattern: String, targetBundleID: String, schemePrefix: String? = nil) {
        self.id = id
        self.name = name
        self.hostPattern = hostPattern
        self.targetBundleID = targetBundleID
        self.schemePrefix = schemePrefix
    }
}

public final class NativeAppMappings {
    public static let shared = NativeAppMappings()
    
    public static let defaultMappings: [AppSchemeMapping] = [
        AppSchemeMapping(name: "Zoom Meetings", hostPattern: "zoom.us", targetBundleID: "us.zoom.xos"),
        AppSchemeMapping(name: "Figma Desktop", hostPattern: "figma.com", targetBundleID: "com.figma.Desktop"),
        AppSchemeMapping(name: "Notion Desktop", hostPattern: "notion.so", targetBundleID: "notion.id", schemePrefix: "notion://"),
        AppSchemeMapping(name: "Spotify", hostPattern: "open.spotify.com", targetBundleID: "com.spotify.client", schemePrefix: "spotify://"),
        AppSchemeMapping(name: "Linear", hostPattern: "linear.app", targetBundleID: "com.linear", schemePrefix: "linear://"),
        AppSchemeMapping(name: "Microsoft Teams", hostPattern: "teams.microsoft.com", targetBundleID: "com.microsoft.teams", schemePrefix: "msteams://")
    ]
    
    public func rewriteURLIfNeeded(url: URL, mapping: AppSchemeMapping) -> URL {
        guard let prefix = mapping.schemePrefix, let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url
        }
        
        let path = components.path
        let query = components.query
        
        var newURLString = prefix.hasSuffix("://") ? prefix : (prefix + "://")
        newURLString += url.host ?? ""
        newURLString += path
        if let q = query, !q.isEmpty {
            newURLString += "?" + q
        }
        
        return URL(string: newURLString) ?? url
    }
}
