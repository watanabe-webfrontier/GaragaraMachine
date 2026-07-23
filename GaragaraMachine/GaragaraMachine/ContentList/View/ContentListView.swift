//  抽選一覧リスト画面
//  ContentListView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct ContentListView: View {
    
    @Environment(\.modelContext) var modelContext
    //新規追加ボタン制御
    @State var isNewAdditionView = false
    //選択したリストのID
    @State var selectedList: SelectedList?
    //抽選リスト取得(ID降順)
    @Query(sort: [
        SortDescriptor(\ContentListDataModel.id, order: .reverse)
    ])
    var contentList: [ContentListDataModel]
    
    var body: some View {
        //固定ヘッダ
        VStack{
            HStack{
                //タイトル
                Text("抽選リスト")
                    .foregroundColor(.originalRed)
                    .frame(maxWidth: .infinity)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 10)
            .zIndex(1) // コンテンツより上に表示
        }
        .frame(maxWidth: .infinity)
        
        VStack(){
            ScrollView(.vertical){
                ForEach(Array(contentList.enumerated()), id: \.offset) {key, val in
                    //リスト選択
                    Button(){
                        //選択したID情報
                        selectedList = SelectedList(id: val.id, type: val.type)
                    }label: {
                        VStack(){
                            if val.type == "numbers" {
                                Text("数字抽選")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            if val.type == "text" {
                                Text("文字抽選")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            if val.type == "numbersMulti" {
                                Text("数字抽選（複数賞品）")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            if val.type == "textMulti" {
                                Text("文字抽選（複数賞品）")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            Text(val.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .fontWeight(.black)
                                .padding(.vertical, 5)
                        }
                        .foregroundStyle(.originalRed)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .padding(.horizontal, 10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(.originalRed, lineWidth: 1)
                        )
                    }
                }
            }
            //抽選画面遷移
            .fullScreenCover(item: $selectedList) {selected in
                switch selected.type {
                    case "numbers":
                        //数字抽選
                        NumbersLotteryResultView(id: selected.id, modelContext: modelContext)
                    
                    case "text":
                        //文字抽選
                        TextLotteryResultView(id: selected.id, modelContext: modelContext)
                    
                    case "numbersMulti":
                        //数字抽選(複数賞品）
                        NumbersMultiplePrizeListView(id: selected.id, modelContext: modelContext)
                    
                    case "textMulti":
                        //文字抽選(複数賞品）
                        TextMultiplePrizeListView(id: selected.id, modelContext: modelContext)
                    
                    default:
                        EmptyView()
                }
            }
            Spacer()
            Button(){
                isNewAdditionView.toggle()
            } label: {
                Text("新規追加")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            //新規追加画面へ遷移
            .fullScreenCover(isPresented: $isNewAdditionView) {
                NewAdditionView()
            }
            
            //AdMob
            bannerView()
                .frame(height: 50)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

//*******************************//
//選択したリストのID
//*******************************//
struct SelectedList: Identifiable {
    let id: String
    let type: String
}

#Preview {
    ContentListView()
}
