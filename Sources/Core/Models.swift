import Foundation

public enum URLMatcher: Codable, Hashable {
    case domain(String)
    case domainAndSubdomains(String)
    case prefix(String)
    case contains(String)
    case regex(String)
    
    public func matches(url: URL) -> Bool {
        let absoluteString = url.absoluteString
        let host = url.host?.lowercased() ?? ""
        
        switch self {
        case .domain(let val):
            return host == val.lowercased()
        case .domainAndSubdomains(let val):
            let target = val.lowercased()
            return host == target || host.hasSuffix("." + target)
        case .prefix(let val):
            return absoluteString.hasPrefix(val)
        case .contains(let val):
            return absoluteString.contains(val)
        case .regex(let val):
            return absoluteString.range(of: val, options: .regularExpression) != nil
        }
    }
}

public enum Destination: Codable, Hashable {
    case primaryBrowser
    case alternativeBrowser
    case prompt
    case browser(bundleID: String, profileID: String?)
    case application(bundleID: String)
}

public struct Rule: Codable, Identifiable, Hashable {
    public var id: UUID
    public var name: String
    public var isEnabled: Bool
    public var sourceBundleIDs: Set<String>
    public var urlMatchers: [URLMatcher]
    public var destination: Destination
    public var openInNewWindow: Bool
    
    public init(
        id: UUID = UUID(),
        name: String,
        isEnabled: Bool = true,
        sourceBundleIDs: Set<String> = [],
        urlMatchers: [URLMatcher] = [],
        destination: Destination,
        openInNewWindow: Bool = false
    ) {
        self.id = id
        self.name = name
        self.isEnabled = isEnabled
        self.sourceBundleIDs = sourceBundleIDs
        self.urlMatchers = urlMatchers
        self.destination = destination
        self.openInNewWindow = openInNewWindow
    }
}

public struct IncomingLink: Sendable {
    public let url: URL
    public let sourceBundleID: String?
    public let receivedAt: Date
    public let isAlternativeOverride: Bool
    
    public init(
        url: URL,
        sourceBundleID: String? = nil,
        receivedAt: Date = Date(),
        isAlternativeOverride: Bool = false
    ) {
        self.url = url
        self.sourceBundleID = sourceBundleID
        self.receivedAt = receivedAt
        self.isAlternativeOverride = isAlternativeOverride
    }
}

public struct RouteRecord: Codable, Identifiable {
    public let id: UUID
    public let originalURL: String
    public let finalURL: String
    public let sourceApp: String?
    public let matchedRuleName: String?
    public let destinationDescription: String
    public let timestamp: Date
    
    public init(
        id: UUID = UUID(),
        originalURL: String,
        finalURL: String,
        sourceApp: String?,
        matchedRuleName: String?,
        destinationDescription: String,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.originalURL = originalURL
        self.finalURL = finalURL
        self.sourceApp = sourceApp
        self.matchedRuleName = matchedRuleName
        self.destinationDescription = destinationDescription
        self.timestamp = timestamp
    }
}

public struct BrowserInfo: Identifiable, Hashable {
    public var id: String { bundleIdentifier }
    public let bundleIdentifier: String
    public let displayName: String
    public let appURL: URL
}
