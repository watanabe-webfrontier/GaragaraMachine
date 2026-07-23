//  文字抽選（複数賞品）賞品リスト画面
//  TextMultiplePrizeListView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct TextMultiplePrizeListView: View {
    //id
    var id: String = ""
    //データ変更、保存をするmodelContextを取得
    @Environment(\.modelContext) var modelContext
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel: TextMultiplePrizeListViewModel
    
    //イニシャライズ
    init(id: String, modelContext: ModelContext){
        self.id = id
        _viewModel = State(wrappedValue: TextMultiplePrizeListViewModel(id: id, modelContext: modelContext))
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
                    .frame(maxWidth: 50, alignment: .leading)
                    
                    //タイトル
                    Text("文字抽選（複数賞品）")
                        .foregroundColor(.originalRed)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .font(.system(size: 18))
                    
                    //編集ボタン
                    Button(){
                        viewModel.isSettingView.toggle()
                    }label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 25))
                            .foregroundStyle(.originalRed)
                            .frame(maxWidth: 10, alignment: .trailing)
                            .padding(.trailing, 10)
                    }
                    .frame(maxWidth: 50, alignment: .trailing)
                    
                    //複数賞品抽選（文字）設定画面へ遷移
                    .fullScreenCover(isPresented: $viewModel.isSettingView, content: {
                        TextMultipleLotterySettingView(
                            id: self.id,
                            modelContext: modelContext,
                            onCloseAll: {
                                //親画面と小画面閉じる
                                viewModel.isSettingView = false
                                dismiss()
                            }
                        )
                    })
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .zIndex(1) // コンテンツより上に表示
                
                //賞品リスト一覧
                ScrollView(.vertical){
                    ForEach(viewModel.prizeListArray.enumerated(), id: \.offset){index, val in
                        Button {
                            //選択した賞品番号
                            viewModel.selectedTextMultiPrizeList = SelectedTextMultiPrizeList(id: id, prizeNo: val["prizeNo"]!)
                        } label: {
                            VStack{
                                //賞品番号
                                Text(val["prizeNo"] ?? "")
                                    .font(.system(size: 14))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                //賞品タイトル
                                Text(val["prizeTitle"] ?? "")
                                    .font(.title.bold())
                                    .minimumScaleFactor(0.5)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .lineLimit(1)
                            .background(.white)
                            .foregroundStyle(.originalRed)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(.originalRed, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.vertical, 4)
                    }
                }
                
                //AdMob
                bannerView()
                    .frame(height: 50)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .onAppear {
                //賞品リスト配列を取得
                viewModel.getPrizeList()
            }

            //抽選結果画面へ遷移
            .fullScreenCover(item: $viewModel.selectedTextMultiPrizeList) {selected in
                TextMultipleLotteryResultView(id: id, prizeNo: Int(selected.prizeNo)!, modelContext: modelContext)
            }
        }
    }
}

//*******************************//
//選択したリストの賞品番号
//*******************************//
struct SelectedTextMultiPrizeList: Identifiable {
    let id: String
    let prizeNo: String
}

#Preview {
    let container = try! ModelContainer(
        for: TextMultipleLotteryResultDataModel.self
    )
    
    TextMultiplePrizeListView(id: "1", modelContext: container.mainContext)
}
