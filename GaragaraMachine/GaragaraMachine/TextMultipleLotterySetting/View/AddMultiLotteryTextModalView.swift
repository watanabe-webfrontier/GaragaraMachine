//  文字抽選（複数賞品）抽選文字追加モーダル
//  AddMultiLotteryTextModalView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct AddMultiLotteryTextModalView: View {
    //抽選文字配列
    @Binding var lotteryTextArray: [String]
    //フォーカス制御
    @FocusState private var isFocused: Bool
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel = AddMultiLotteryTextModalViewModel()
    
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
                Text("抽選文字追加")
                    .foregroundColor(.originalRed)
                    .frame(maxWidth: .infinity)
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
            
            HStack{
                TextField("抽選する文字を入力してください", text: $viewModel.lotteryText)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.originalRed, lineWidth: 1)
                    )
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.default)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(TextAlignment.leading)
                    .focused($isFocused)
                    .onChange(of: viewModel.lotteryText) {
                        if viewModel.lotteryText.count > 20 {
                            viewModel.lotteryText = String(String(viewModel.lotteryText).prefix(20))
                        }
                    }
                
                Button(){
                    if viewModel.lotteryText != "" {
                        //バリデーション
                        viewModel.lotteryTextValidate()
                        if viewModel.errCheck == false {
                            //リスト追加
                            viewModel.lotteryTextArray.append(viewModel.lotteryText)
                            viewModel.lotteryText = ""
                            
                            //設定画面の抽選文字配列へ代入
                            lotteryTextArray = viewModel.lotteryTextArray
                            
                            //抽選文字テキストフィールドからフォーカスを一時的に外して付け直す
                            isFocused = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                isFocused = true
                            }
                        }
                    }
                    
                }label: {
                    Text("追加")
                        .frame(maxWidth: 70)
                        .padding(5)
                        .background(.originalRed)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                }
                .frame(maxWidth: 70, alignment: .trailing)
            }
            
            //抽選文字リスト
            ScrollView(.vertical){
                ForEach(viewModel.lotteryTextArray.indices, id: \.self){index in
                    HStack{
                        Button(){
                            viewModel.isDeleteLotteryTextAlert.toggle()
                            viewModel.selectIndex = index
                        }label: {
                            Image(systemName: "trash.fill")
                                .font(Font.title2)
                                .foregroundStyle(.originalRed)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: 3)
                        
                        Text("\(lotteryTextArray[index])")
                            .font(.system(size: 20))
                            .frame(maxWidth: .infinity, alignment: .trailing)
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
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            viewModel.lotteryTextArray = lotteryTextArray
        }
        
        //バリデーションエラー時のアラート表示
        .alert(isPresented: $viewModel.errCheck) {
            Alert(title: Text("エラー"),
                  message: Text(viewModel.errMessage),
                  dismissButton: .default(Text("OK")))
        }
        
        //抽選文字削除アラート
        .alert("", isPresented: $viewModel.isDeleteLotteryTextAlert) {
            Button("はい") {
                //リスト削除
                viewModel.lotteryTextArray.remove(at: viewModel.selectIndex!)
                
                //設定画面の抽選文字配列へ代入
                lotteryTextArray = viewModel.lotteryTextArray
            }
            Button("いいえ", role: .cancel) {}
        } message: {
            Text("選択した抽選文字を削除しますよろしいですか？")
        }
    }
}

#Preview {
    AddMultiLotteryTextModalView(lotteryTextArray: .constant([]))
}
