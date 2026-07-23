//  文字抽選除外文字追加モーダル
//  AddNotTextModalView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct AddNotTextModalView: View {
    //抽選文字配列
    @Binding var lotteryTextArray: [String]
    //除外文字配列
    @Binding var notTextArray: [String]
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel = AddNotTextModalViewModel()
    
    
    var body: some View {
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
                Text("除外する文字追加")
                    .foregroundColor(.originalRed)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.system(size: 18))
                
                //右側ボタン
                Text("")
                    .frame(maxWidth: 30, alignment: .trailing)
                    .padding()
                    .font(.system(size: 20))
                    .foregroundStyle(.originalRed)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .zIndex(1) // コンテンツより上に表示
            
            ZStack{
                VStack{
                    Spacer()
                        .frame(height: 60)
                    HStack{
                        Button(){
                            if !viewModel.selectItem.isEmpty {
                                //バリデーション
                                viewModel.notTextValidate(notText: viewModel.selectItem)
                                if viewModel.errCheck == false {
                                    viewModel.notTextArray.append(viewModel.selectItem)
                                    
                                    //設定画面の除外文字配列へ代入
                                    notTextArray = viewModel.notTextArray
                                }
                            }
                        }label: {
                            Text("追加")
                                .font(.system(size: 20))
                                .frame(maxWidth: 210, maxHeight: 50)
                                .padding(5)
                                .background(.originalRed)
                                .foregroundStyle(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                        }
                        .frame(maxWidth: 210, maxHeight: 50, alignment: .center)
                    }
                    
                    //除外文字リスト
                    ScrollView(.vertical){
                        ForEach(viewModel.notTextArray.indices, id: \.self){index in
                            HStack{
                                Button(){
                                    viewModel.isDeleteNotTextAlert.toggle()
                                    viewModel.selectIndex = index
                                }label: {
                                    Image(systemName: "trash.fill")
                                        .font(Font.title2)
                                        .foregroundStyle(.originalRed)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                                .frame(maxWidth: 3)
                                
                                Text("\(viewModel.notTextArray[index])")
                                    .font(.system(size: 20))
                                    .frame(maxWidth: .infinity, alignment: .center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundStyle(.originalRed)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8.0)
                                    .stroke(.originalRed, lineWidth: 1)
                            )
                        }
                    }
                }
                
                VStack{
                    //ホイールピッカーVIEW
                    WheelPickerView(list: viewModel.lotteryTextArray){selected in
                        viewModel.selectItem = selected
                    }
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            viewModel.lotteryTextArray = lotteryTextArray
            viewModel.notTextArray = notTextArray
        }
        
        //バリデーションエラー時のアラート表示
        .alert(isPresented: $viewModel.errCheck) {
            Alert(title: Text("エラー"),
                  message: Text(viewModel.errMessage),
                  dismissButton: .default(Text("OK")))
        }
        
        //除外文字削除アラート
        .alert("", isPresented: $viewModel.isDeleteNotTextAlert) {
            Button("はい") {
                //リスト削除
                viewModel.notTextArray.remove(at: viewModel.selectIndex!)
                
                //設定画面の除外文字配列へ代入
                notTextArray = viewModel.notTextArray
            }
            Button("いいえ", role: .cancel) {}
        } message: {
            Text("選択した除外文字を削除しますよろしいですか？")
        }
    }
}

#Preview {
    AddNotTextModalView(lotteryTextArray: .constant([]), notTextArray: .constant([]))
}
