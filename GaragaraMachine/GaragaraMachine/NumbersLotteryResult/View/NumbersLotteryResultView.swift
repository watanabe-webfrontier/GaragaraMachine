//  数字抽選結果画面
//  NumbersLotteryResultView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct NumbersLotteryResultView: View {
    //id
    var id: String = ""
    //データ変更、保存をするmodelContextを取得
    @Environment(\.modelContext) var modelContext
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel: NumbersLotteryResultViewModel
    
    //イニシャライズ
    init(id: String, modelContext: ModelContext){
        self.id = id
        _viewModel = State(wrappedValue: NumbersLotteryResultViewModel(id: id, modelContext: modelContext))
    }
    
    var body: some View {
        ZStack{
            VStack{
                //固定ヘッダ
                HStack{
                    //戻るボタン
                    Button(){
                        dismiss()
                    } label: {
                        Text("×")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .font(.system(size: 30))
                            .foregroundStyle(.originalRed)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    //タイトル
                    Text("数字抽選")
                        .foregroundColor(.originalRed)
                        .frame(maxWidth: .infinity)
                        .font(.system(size: 18))
                    Spacer()
                    
                    //編集ボタン
                    Button(){
                        viewModel.isNumbersLotterySettingView.toggle()
                    }label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 25))
                            .foregroundStyle(.originalRed)
                            .frame(maxWidth: 10, alignment: .trailing)
                            .padding(.trailing, 10)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    //数字抽選設定画面へ遷移
                    .fullScreenCover(isPresented: $viewModel.isNumbersLotterySettingView, content: {
                        NumbersLotterySettingView(
                            id: self.id,
                            modelContext: modelContext,
                            onCloseAll: {
                                //親画面と小画面閉じる
                                viewModel.isNumbersLotterySettingView = false
                                dismiss()
                            }
                        )
                    })
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .zIndex(1) // コンテンツより上に表示
                
                //タイトル
                Text(viewModel.title)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.system(size: 20))
                    .foregroundStyle(.originalRed)
                
                //抽選アイテム一覧
                ScrollView(.vertical){
                    //抽選アイテムのカラム表示
                    LazyVGrid(columns: viewModel.columns, spacing: 5) {
                        ForEach(viewModel.items.enumerated(), id: \.offset){index, val in
                            VStack{
                                //回数表示
                                Text(val["no"] ?? "")
                                    .font(.system(size: 14))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                //抽選結果
                                Text(val["item"] ?? "")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .font(.title.bold())
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .background(.originalPink)
                            .foregroundStyle(.originalRed)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                Spacer()
                HStack{
                    VStack{
                        //一括抽選ボタン
                        Button(){
                            //一括抽選処理
                            viewModel.bulkLottery()
                        } label: {
                            Text("一括抽選")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .font(.title.bold())
                                .background(.originalRed)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        //リセットボタン
                        Button(){
                            //リセットアラート表示
                            viewModel.isResetAlert.toggle()
                        } label: {
                            Text("リセット")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .font(.title.bold())
                                .background(.originalRed)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        //リセットアラート
                        .alert("", isPresented: $viewModel.isResetAlert) {
                            Button("はい") {
                                //リセット処理
                                viewModel.reset()
                            }
                            Button("いいえ", role: .cancel) {}
                        } message: {
                            Text("抽選結果をリセットしますか？")
                        }
                    }
                    Color.clear
                        .frame(width: 20)
                    //抽選ボタン
                    Button(){
                        //抽選処理
                        viewModel.lottery()
                    } label: {
                        Text("抽選")
                            .frame(maxWidth: .infinity, maxHeight: 110)
                            .padding()
                            .font(.title.bold())
                            .background(.originalRed)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .frame(height: 140)
                
                //AdMob
                bannerView()
                    .frame(height: 50)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .onAppear {
                //数字抽選結果データ取得　抽選アイテム一覧配列を取得
                viewModel.getLotteryResultData()
            }
            
            //抽選アニメーション
            if viewModel.isLotteryAnimating{
                lotteryAnimatingView()
            }
            
            //抽選結果表示
            if viewModel.isLotteryResult{
                rotteryResultView()
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: NumbersLotteryResultDataModel.self
    )
    
    NumbersLotteryResultView(id: "1", modelContext: container.mainContext)
}
