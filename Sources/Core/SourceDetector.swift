import AppKit
import CoreServices

public struct SourceAppInfo {
    public let processIdentifier: pid_t?
    public let bundleIdentifier: String?
    public let displayName: String?
}

public enum SourceDetector {
    public static func captureCurrentSender() -> SourceAppInfo {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              let pidDescriptor = event.attributeDescriptor(forKeyword: keySenderPIDAttr) else {
            // Fallback: check previously active frontmost application
            if let running = NSWorkspace.shared.frontmostApplication,
               running.bundleIdentifier != Bundle.main.bundleIdentifier {
                return SourceAppInfo(
                    processIdentifier: running.processIdentifier,
                    bundleIdentifier: running.bundleIdentifier,
                    displayName: running.localizedName
                )
            }
            return SourceAppInfo(processIdentifier: nil, bundleIdentifier: nil, displayName: nil)
        }
        
        let pid = pid_t(pidDescriptor.int32Value)
        let runningApp = NSRunningApplication(processIdentifier: pid)
        
        return SourceAppInfo(
            processIdentifier: pid,
            bundleIdentifier: runningApp?.bundleIdentifier,
            displayName: runningApp?.localizedName
        )
    }
}
