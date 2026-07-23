//  サウンドファイル再生マネージャー
//  SoundManager.swift
//  GaragaraMachine
//
//

import AVFoundation

class SoundManager {
    
    static var audioPlayer: AVAudioPlayer?
    
    //サウンドファイル再生（第１引数：サウンドファイル名　第２引数：再生時間（秒））
    static func play(_ soundName: String, duration: Double) {
        
        guard let url = Bundle.main.url(forResource: soundName, withExtension: "m4a") else {
            print("音声ファイルが見つかりません")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.play()
            
            //指定の時間で停止
            DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                audioPlayer?.stop()
            }
        } catch {
            print("音声再生エラー")
        }
    }
}
