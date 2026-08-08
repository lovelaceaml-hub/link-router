import XCTest
@testable import LinkRouter

final class LinkRouterTests: XCTestCase {
    
    func testTrackingCleanerStripsUTMAndGCLID() {
        let cleaner = TrackingCleaner.shared
        let rawURL = URL(string: "https://example.com/page?utm_source=twitter&utm_medium=social&gclid=12345&keep_this=yes")!
        
        let cleaned = cleaner.clean(url: rawURL)
        
        XCTAssertTrue(cleaned.absoluteString.contains("keep_this=yes"))
        XCTAssertFalse(cleaned.absoluteString.contains("utm_source"))
        XCTAssertFalse(cleaned.absoluteString.contains("utm_medium"))
        XCTAssertFalse(cleaned.absoluteString.contains("gclid"))
    }
    
    func testRuleEngineDomainMatch() {
        let rule = Rule(
            name: "Work Domain Rule",
            isEnabled: true,
            urlMatchers: [.domainAndSubdomains("company.com")],
            destination: .alternativeBrowser
        )
        let engine = RuleEngine(rules: [rule])
        
        let targetURL = URL(string: "https://sub.company.com/project")!
        let matched = engine.evaluate(url: targetURL, sourceBundleID: nil)
        
        XCTAssertNotNil(matched)
        XCTAssertEqual(matched?.name, "Work Domain Rule")
    }
    
    func testNativeAppMappingRewrite() {
        let mapping = AppSchemeMapping(
            name: "Notion",
            hostPattern: "notion.so",
            targetBundleID: "notion.id",
            schemePrefix: "notion://"
        )
        let rawURL = URL(string: "https://notion.so/workspace/page-123")!
        let rewritten = NativeAppMappings.shared.rewriteURLIfNeeded(url: rawURL, mapping: mapping)
        
        XCTAssertTrue(rewritten.absoluteString.hasPrefix("notion://"))
    }
    
    func testProfileDetectorRunsWithoutCrashing() {
        let profiles = ProfileDetector.shared.detectProfiles(for: "com.google.Chrome")
        XCTAssertNotNil(profiles)
    }
}
