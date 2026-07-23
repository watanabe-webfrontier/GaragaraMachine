//  複数賞品抽選式（数字）結果画面
//  NumbersMultipleLotteryResultView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct NumbersMultipleLotteryResultView: View {
    //データ変更、保存をするmodelContextを取得
    @Environment(\.modelContext) var modelContext
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel: NumbersMultipleLotteryResultViewModel
    
    //イニシャライズ
    init(id: String, prizeNo: Int, modelContext: ModelContext){
        _viewModel = State(wrappedValue: NumbersMultipleLotteryResultViewModel(id: id, prizeNo: prizeNo, modelContext: modelContext))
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
                    .frame(maxWidth: 70, alignment: .leading)
                    
                    //タイトル
                    Text("数字抽選（複数賞品）")
                        .foregroundColor(.originalRed)
                        .frame(maxWidth: .infinity)
                        .font(.system(size: 18))
                    Spacer()
                    
                    Text("")
                        .frame(maxWidth: 70)
                    //編集ボタン
//                    Button(){
//                        isSettingView.toggle()
//                    }label: {
//                        Image(systemName: "gearshape")
//                            .font(.system(size: 25))
//                            .foregroundStyle(.originalRed)
//                            .frame(maxWidth: 10, alignment: .trailing)
//                            .padding(.trailing, 10)
//                    }
//                    .frame(maxWidth: .infinity, alignment: .trailing)
//                    //数字抽選設定画面へ遷移
//                    .fullScreenCover(isPresented: $isSettingView, content: {
//                        NumbersMultipleLotterySettingView(
//                            id: self.id,
//                            onCloseAll: {
//                                //親画面と小画面閉じる
//                                isSettingView = false
//                                dismiss()
//                            }
//                        )
//                    })
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .zIndex(1) // コンテンツより上に表示
                
                //賞品タイトル
                Text(viewModel.prizeTitle)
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
                //複数賞品抽選式（数字）結果データ取得　抽選アイテム一覧配列を取得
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
        for: NumbersMultipleResultDataModel.self
    )
    
    NumbersMultipleLotteryResultView(id: "1", prizeNo: 1, modelContext: container.mainContext)
}
