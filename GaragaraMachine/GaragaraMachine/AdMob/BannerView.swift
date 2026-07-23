//
//  BannerView.swift
//  GaragaraMachine
//
//

import SwiftUI
import GoogleMobileAds

struct bannerView: UIViewRepresentable {
    
    func makeUIView(context: Context) -> BannerView {
        
        let banner = BannerView(adSize: AdSizeBanner)
        
        //テスト広告ID
        banner.adUnitID = "ca-app-pub-3940256099942544/2435281174"
        
        banner.rootViewController =
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .windows
            .first?
            .rootViewController
        
        banner.load(Request())
        
        return banner
    }
    
    func updateUIView(_ uiView: BannerView, context: Context) {
    }
}

#Preview {
    bannerView()
}
