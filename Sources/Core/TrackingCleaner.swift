import Foundation

public final class TrackingCleaner {
    public static let shared = TrackingCleaner()
    
    public static let defaultTrackingParameters: Set<String> = [
        // Google & Analytics
        "utm_source", "utm_medium", "utm_campaign", "utm_term", "utm_content", "utm_cid", "utm_reader",
        "gclid", "gclsrc", "dclid", "ga_source", "ga_medium", "ga_term", "ga_content", "ga_campaign", "ga_place",
        // Facebook & Meta
        "fbclid", "fb_action_ids", "fb_action_types", "fb_source", "fb_ref", "action_object_map", "action_type_map", "action_ref_map",
        // Twitter & X
        "twclid", "t", "s",
        // YouTube / Google Sharing
        "si", "pp", "feature",
        // Microsoft / Bing
        "msclkid",
        // HubSpot & Email Marketing
        "_hsenc", "_hsmi", "hsCtaTracking", "hsa_cam", "hsa_grp", "hsa_mt", "hsa_src", "hsa_ad", "hsa_acc", "hsa_net", "hsa_kw", "hsa_tgt", "hsa_ver",
        "mc_eid", "mc_cid",
        // Amazon
        "tag", "ref_", "pf_rd_r", "pf_rd_m", "pf_rd_s", "pf_rd_t", "pf_rd_p", "pf_rd_i",
        // TikTok, Instagram, Pinterest
        "ttclid", "igshid", "epik",
        // General Tracking
        "cmpid", "referrer", "ref", "affiliate", "aff_id", "clickid"
    ]
    
    private var trackingParameters: Set<String>
    
    public init(trackingParameters: Set<String> = TrackingCleaner.defaultTrackingParameters) {
        self.trackingParameters = trackingParameters
    }
    
    public func clean(url: URL) -> URL {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems, !queryItems.isEmpty else {
            return url
        }
        
        let cleanedItems = queryItems.filter { item in
            !trackingParameters.contains(item.name.lowercased())
        }
        
        if cleanedItems.isEmpty {
            components.queryItems = nil
        } else {
            components.queryItems = cleanedItems
        }
        
        return components.url ?? url
    }
}
