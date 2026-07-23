//  新規追加画面
//  NewAdditionView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct NewAdditionView: View {
    //データ変更、保存をするmodelContextを取得
    @Environment(\.modelContext) var modelContext
    @Environment(\.dismiss) private var dismiss
    @State var isNumericLottery: Bool = false
    @State var isTextLottery: Bool = false
    @State var isNumericMultipleLottery: Bool = false
    @State var isTextMultipleLottery: Bool = false
    
    @State var isSeiftData: Bool = false
    
    var body: some View {
        VStack {
            Spacer()
            
            //数字抽選式
            Button(){
                isNumericLottery.toggle()
            } label: {
                Text("数字抽選")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalPink)
                    .foregroundStyle(.originalRed)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .fullScreenCover(isPresented: $isNumericLottery) {
                NumbersLotterySettingView(id: "", modelContext: modelContext)
            }
            
            //文字抽選式
            Button(){
                isTextLottery.toggle()
            } label: {
                Text("文字抽選")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalPink)
                    .foregroundStyle(.originalRed)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .fullScreenCover(isPresented: $isTextLottery) {
                TextLotterySettingView(id: "", modelContext: modelContext)
            }
            
            //複数賞品抽選式（数字）
            Button(){
                isNumericMultipleLottery.toggle()
            } label: {
                Text("数字抽選（複数賞品）")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalPink)
                    .foregroundStyle(.originalRed)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .fullScreenCover(isPresented: $isNumericMultipleLottery) {
                NumbersMultipleLotterySettingView(id: "", modelContext: modelContext)
            }
            
            //複数賞品抽選式（文字）
            Button(){
                isTextMultipleLottery.toggle()
            } label: {
                Text("文字抽選（複数賞品）")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalPink)
                    .foregroundStyle(.originalRed)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .fullScreenCover(isPresented: $isTextMultipleLottery) {
                TextMultipleLotterySettingView(id: "", modelContext: modelContext)
            }
            Spacer()
            Button(){
                dismiss()
            } label: {
                Text("戻る")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            
            //AdMob
            bannerView()
                .frame(height: 50)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NewAdditionView()
}
