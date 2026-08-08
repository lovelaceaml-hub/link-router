import Foundation

public final class RuleEngine {
    public var rules: [Rule]
    
    public init(rules: [Rule] = []) {
        self.rules = rules
    }
    
    public func evaluate(url: URL, sourceBundleID: String?) -> Rule? {
        for rule in rules where rule.isEnabled {
            // Check source app condition if specified
            if !rule.sourceBundleIDs.isEmpty {
                guard let source = sourceBundleID, rule.sourceBundleIDs.contains(source) else {
                    continue
                }
            }
            
            // Check URL matchers (if empty, matches all URLs for specified source app)
            if rule.urlMatchers.isEmpty {
                if !rule.sourceBundleIDs.isEmpty {
                    return rule
                }
            } else {
                let matches = rule.urlMatchers.contains { matcher in
                    matcher.matches(url: url)
                }
                if matches {
                    return rule
                }
            }
        }
        return nil
    }
}
