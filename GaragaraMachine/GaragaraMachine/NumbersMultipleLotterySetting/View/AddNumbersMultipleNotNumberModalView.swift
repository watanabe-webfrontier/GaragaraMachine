//  除外数字追加モーダル
//  AddNumbersMultipleNotNumberModalView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct AddNumbersMultipleNotNumberModalView: View {
    //抽選数字FROM
    @State var numFrom: Int? = nil
    //抽選数字TO
    @State var numTo: Int? = nil
    //賞品リスト配列
    @Binding var notNumberArray: [Int]
    //フォーカス制御
    @FocusState private var isFocused: Bool
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel = AddNumbersMultipleNotNumberModalViewModel()
    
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
                Text("除外する数字設定")
                    .foregroundColor(.originalRed)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.system(size: 18))
                
                //右側ボタン
                Text("")
                    .frame(maxWidth: 40, alignment: .trailing)
                    .padding()
                    .font(.system(size: 20))
                    .foregroundStyle(.originalRed)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .zIndex(1) // コンテンツより上に表示
            
            //出現しない数字設定
            HStack{
                TextField("", value: $viewModel.inputNotNumber, format: .number)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.originalRed, lineWidth: 1)
                    )
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 70)
                    .keyboardType(.numberPad)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(TextAlignment.trailing)
                    .onChange(of: viewModel.inputNotNumber) {
                        if String(abs(viewModel.inputNotNumber ?? 0)).count > 4 {
                            viewModel.inputNotNumber = Int(String(abs(viewModel.inputNotNumber!)).prefix(4))
                        }
                    }
                
                Button(){
                    if viewModel.inputNotNumber != nil {
                        //出現しない数字設定バリデーションチェック
                        viewModel.notInputNumberValidate()
                        if viewModel.errCheck == false {
                            //リスト追加
                            viewModel.notNumberArray.append(viewModel.inputNotNumber!)
                            viewModel.inputNotNumber = nil
                            
                            //設定画面の除外数字配列へ代入
                            notNumberArray = viewModel.notNumberArray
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
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            //出現しない数字入力リスト
            ScrollView(.vertical){
                ForEach(viewModel.notNumberArray.indices, id: \.self){index in
                    HStack{
                        Button(){
                            viewModel.isDeleteNotNumberAlert.toggle()
                            viewModel.selectIndex = index
                         }label: {
                            Image(systemName: "trash.fill")
                                .font(Font.title2)
                                .foregroundStyle(.originalRed)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                        .frame(maxWidth: 3)
                        
                        Spacer()
                        Text("\(viewModel.notNumberArray[index])")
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
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear(){
            viewModel.numFrom = numFrom
            viewModel.numTo = numTo
            viewModel.notNumberArray = notNumberArray
        }
        //バリデーションエラー時のアラート表示
        .alert(isPresented: $viewModel.errCheck) {
            Alert(title: Text("エラー"),
                  message: Text(viewModel.errMessage),
                  dismissButton: .default(Text("OK")))
        }
        
        //除外文字削除アラート
        .alert("", isPresented: $viewModel.isDeleteNotNumberAlert) {
            Button("はい") {
                //リスト削除
                viewModel.notNumberArray.remove(at: viewModel.selectIndex!)
                
                //設定画面の除外数字配列へ代入
                notNumberArray = viewModel.notNumberArray
            }
            Button("いいえ", role: .cancel) {}
        } message: {
            Text("選択した除外文字を削除しますよろしいですか？")
        }
    }
}

#Preview {
    AddNumbersMultipleNotNumberModalView(notNumberArray: .constant([]))
}
