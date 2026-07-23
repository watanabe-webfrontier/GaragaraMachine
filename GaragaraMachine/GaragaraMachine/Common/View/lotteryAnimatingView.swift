//  抽選器回転アニメーション
//  lotteryAnimatingView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct lotteryAnimatingView: View {
    
    @State private var angle: Double = 0
    
    var body: some View {
        Color.black.opacity(0.4) // 半透明背景
            .ignoresSafeArea()
        
        VStack{
            ZStack{
                //台座
                Image("daiza")
                    .resizable()
                    .frame(width: 200, height: 200)
                    .offset(x: 0, y: 20)
                
                //画像を3秒かけて１回転させる
                Image("garagara")
                    .resizable()
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(angle))
                    .animation(.easeInOut(duration: 3.0), value: angle)
                    .onAppear {
                        angle = 360
                    }
            }
        }
        .offset(x: 0, y: -20)
        .onAppear {
            //3秒間効果音を鳴らす
            SoundManager.play("garaPon", duration: 3.0)
        }
    }
}

#Preview {
    lotteryAnimatingView()
}
