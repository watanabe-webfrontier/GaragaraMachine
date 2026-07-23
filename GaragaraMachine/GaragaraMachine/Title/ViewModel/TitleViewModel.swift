//
//  TitleViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import AppTrackingTransparency

@Observable
final class TitleViewModel {
    //ATTダイアログ表示
    func ATTrackingCheck() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            ATTrackingManager.requestTrackingAuthorization { status in
                
                switch status {
                case .authorized:
                    print("許可")
                case .denied:
                    print("拒否")
                case .restricted:
                    print("制限")
                case .notDetermined:
                    print("未選択")
                @unknown default:
                    break
                }
            }
        }
    }
}
