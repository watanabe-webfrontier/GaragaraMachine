//
//  IDFAView.swift
//  GaragaraMachine
//
//

import SwiftUI
import AdSupport
import AppTrackingTransparency

struct IDFAView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("IDFA確認テスト")
                .font(.title)
            
            Button("IDFAを再取得") {
                printIDFA()
            }
        }
        // 画面が表示されたタイミングでダイアログとIDFA取得を実行
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            requestTrackingAuthorization()
        }
    }
    
    // ATTダイアログの表示リクエスト
    func requestTrackingAuthorization() {
        // 少し遅らせて実行すると、起動時の画面描画と被らず安定してダイアログが出ます
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            ATTrackingManager.requestTrackingAuthorization { status in
                switch status {
                case .authorized:
                    print("許可されました")
                    printIDFA()
                case .denied:
                    print("拒否されました")
                    printIDFA() // 拒否時は00000...になります
                case .notDetermined:
                    print("未決定")
                case .restricted:
                    print("制限されています")
                @unknown default:
                    break
                }
            }
        }
    }
    
    // IDFAの取得と出力
    func printIDFA() {
        let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
        print("[DEBUG] IDFA: \(idfa)")
        print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    }
}

#Preview {
    IDFAView()
}
