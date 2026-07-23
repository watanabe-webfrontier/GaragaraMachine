//  抽選結果表示
//  rotteryResultView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct rotteryResultView: View {
    
    var body: some View {
        Color.black.opacity(0.4) // 半透明背景
            .ignoresSafeArea()
        
        VStack{
            Text("\(rotteryResultModel.result)")
                .frame(maxWidth: .infinity)
                .padding()
                .font(.title.bold())
                .background(.white)
                .foregroundStyle(.originalRed)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .minimumScaleFactor(0.5)
        }
    }
}

#Preview {
    rotteryResultView()
}
