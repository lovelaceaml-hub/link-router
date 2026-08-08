import SwiftUI

public struct PickerView: View {
    let url: URL
    let sourceApp: String?
    let onSelect: (BrowserInfo) -> Void
    let onCopy: () -> Void
    let onCancel: () -> Void
    
    @State private var installedBrowsers: [BrowserInfo] = []
    
    public init(
        url: URL,
        sourceApp: String?,
        onSelect: @escaping (BrowserInfo) -> Void,
        onCopy: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.url = url
        self.sourceApp = sourceApp
        self.onSelect = onSelect
        self.onCopy = onCopy
        self.onCancel = onCancel
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "link.circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.blue)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Open Link")
                        .font(.headline)
                    Text(url.absoluteString)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer()
                Button(action: onCancel) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
            
            Divider()
            
            Text("Choose Destination:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                ForEach(installedBrowsers) { browser in
                    Button {
                        onSelect(browser)
                    } label: {
                        VStack(spacing: 8) {
                            Image(nsImage: NSWorkspace.shared.icon(forFile: browser.appURL.path))
                                .resizable()
                                .frame(width: 36, height: 36)
                            Text(browser.displayName)
                                .font(.caption)
                                .lineLimit(1)
                        }
                        .padding(10)
                        .frame(minWidth: 80)
                        .background(Color.primary.opacity(0.05))
                        .cornerRadius(10)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            HStack {
                Button("Copy URL") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(url.absoluteString, forType: .string)
                    onCopy()
                }
                .font(.caption)
                
                Spacer()
                
                if let source = sourceApp {
                    Text("From: \(source)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .frame(width: 480)
        .onAppear {
            installedBrowsers = BrowserLauncher.shared.installedBrowsers()
        }
    }
}
