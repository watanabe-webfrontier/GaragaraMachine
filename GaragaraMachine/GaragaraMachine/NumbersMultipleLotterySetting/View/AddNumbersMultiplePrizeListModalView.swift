//  賞品リスト追加モーダル
//  AddNumbersMultiplePrizeListModalView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct AddNumbersMultiplePrizeListModalView: View {
    //抽選数字FROM
    @State var numFrom: Int? = 0
    //抽選数字TO
    @State var numTo: Int? = 0
    //重複抽選フラグ
    @State var duplicateFlag: Bool = false
    //賞品リスト配列
    @Binding var prizeListArray: [[String:String]]
    //出現しない数字配列
    @State var notNumberArray: [Int] = []
    //フォーカス制御
    @FocusState private var isFocused: Bool
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //ViewModel
    @State var viewModel = AddNumbersMultiplePrizeListModalViewModel()
    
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
                    Text("賞品リスト")
                        .foregroundColor(.originalRed)
                        .frame(maxWidth: .infinity)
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
                
                HStack{
                    TextField("賞品名を入力してください", text: $viewModel.prizeTitle)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(.originalRed, lineWidth: 1)
                        )
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.default)
                        .frame(maxWidth: .infinity)
                        .multilineTextAlignment(TextAlignment.leading)
                        .focused($isFocused)
                        .onChange(of: viewModel.prizeTitle) {
                            if viewModel.prizeTitle.count > 15 {
                                viewModel.prizeTitle = String(String(viewModel.prizeTitle).prefix(15))
                            }
                        }
                    
                    Button(){
                        //賞品リスト追加バリデーション
                        viewModel.prizeListvalidate()
                        if viewModel.errCheck == false {
                            //リスト追加
                            viewModel.prizeListArray.append([
                                "prizeTitle": viewModel.prizeTitle,
                                "prizeLotteryCount": String(viewModel.prizeLotteryCount!)
                            ])
                            
                            viewModel.prizeTitle = ""
                            viewModel.prizeLotteryCount = nil
                            
                            //設定画面の賞品リスト配列へ代入
                            prizeListArray = viewModel.prizeListArray
                            
                            //賞品名テキストフィールドからフォーカスを一時的に外して付け直す
                            isFocused = false
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                isFocused = true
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
                HStack{
                    Text("抽選回数")
                        .foregroundColor(.originalRed)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .font(.system(size: 18))
                    TextField("", value: $viewModel.prizeLotteryCount, format: .number)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(.originalRed, lineWidth: 1)
                        )
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.default)
                        .frame(maxWidth: 100, alignment: .trailing)
                        .multilineTextAlignment(TextAlignment.trailing)
                        .onChange(of: viewModel.prizeLotteryCount) {
                            if String(abs(viewModel.prizeLotteryCount ?? 0)).count > 3 {
                                viewModel.prizeLotteryCount = Int(String(viewModel.prizeLotteryCount!).prefix(3))
                            }
                        }
                    Text("")
                        .frame(maxWidth: 70)
                }
                //賞品リスト
                ScrollView(.vertical){
                    ForEach(Array(viewModel.prizeListArray.enumerated()), id: \.offset) {key, val in
                        VStack{
                            HStack{
                                Button(){
                                    viewModel.isDeletePrizeListAlert.toggle()
                                    viewModel.selectIndex = key
                                }label: {
                                    Image(systemName: "trash.fill")
                                        .font(Font.title2)
                                        .foregroundStyle(.originalRed)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                                .frame(maxWidth: 3)
                                
                                //編集ボタン
                                Button(){
                                    viewModel.editPrizeTitle        = val["prizeTitle"]!
                                    viewModel.editPrizeLotteryCount = Int(val["prizeLotteryCount"]!)
                                    viewModel.editSelectKey         = key
                                    //賞品リスト編集
                                    withAnimation(){
                                        viewModel.isShowEditPrizeList.toggle()
                                    }
                                }label: {
                                    VStack{
                                        Text("\(viewModel.prizeListArray[key]["prizeTitle"] ?? "")")
                                            .font(.system(size: 20))
                                            .frame(maxWidth: .infinity, alignment: .center)
                                        Spacer()
                                        Text("抽選回数：\(viewModel.prizeListArray[key]["prizeLotteryCount"] ?? "")")
                                            .frame(maxWidth: .infinity, alignment: .center)
                                    }
                                }
                            }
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
            .onAppear() {
                viewModel.numFrom = numFrom!
                viewModel.numTo = numTo!
                viewModel.duplicateFlag = duplicateFlag
                viewModel.prizeListArray = prizeListArray
                viewModel.notNumberArray = notNumberArray
            }
            //バリデーションエラー時のアラート表示
            .alert(isPresented: $viewModel.errCheck) {
                Alert(title: Text("エラー"),
                      message: Text(viewModel.errMessage),
                      dismissButton: .default(Text("OK")))
            }
            
            //賞品削除アラート
            .alert("", isPresented: $viewModel.isDeletePrizeListAlert) {
                Button("はい") {
                    //リスト削除
                    viewModel.prizeListArray.remove(at: viewModel.selectIndex!)
                    
                    //設定画面の賞品リスト配列へ代入
                    prizeListArray = viewModel.prizeListArray
                }
                Button("いいえ", role: .cancel) {}
            } message: {
                Text("選択した賞品を削除しますよろしいですか？")
            }
            
            //********************************************
            //賞品リスト編集画面
            //********************************************
            if viewModel.isShowEditPrizeList {
                VStack{
                    Spacer()
                        .frame(height: 100)
                    VStack {
                        VStack{
                            TextField("賞品名を入力してください", text: $viewModel.editPrizeTitle)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(.originalRed, lineWidth: 1)
                                )
                                .padding()
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.default)
                                .frame(maxWidth: .infinity)
                                .multilineTextAlignment(TextAlignment.leading)
                                .onChange(of: viewModel.editPrizeTitle) {
                                    if viewModel.editPrizeTitle.count > 15 {
                                        viewModel.editPrizeTitle = String(String(viewModel.editPrizeTitle).prefix(15))
                                    }
                                }
                            
                            HStack{
                                Text("抽選回数")
                                    .foregroundColor(.originalRed)
                                    .frame(maxWidth: .infinity, alignment: .trailing)
                                    .font(.system(size: 18))
                                TextField("", value: $viewModel.editPrizeLotteryCount, format: .number)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(.originalRed, lineWidth: 1)
                                    )
                                    .textFieldStyle(.roundedBorder)
                                    .keyboardType(.default)
                                    .frame(maxWidth: 100, alignment: .trailing)
                                    .multilineTextAlignment(TextAlignment.trailing)
                                    .onChange(of: viewModel.editPrizeLotteryCount) {
                                        if String(abs(viewModel.editPrizeLotteryCount ?? 0)).count > 3 {
                                            viewModel.editPrizeLotteryCount = Int(String(viewModel.editPrizeLotteryCount!).prefix(3))
                                        }
                                    }
                                Text("")
                                    .frame(maxWidth: 70)
                            }
                        }
                        .frame(height: 200)
                        
                        HStack{
                            Button {
                                withAnimation(){
                                    viewModel.isShowEditPrizeList.toggle()
                                }
                            }label: {
                                Text("キャンセル")
                                    .font(Font.system(size: 20))
                                    .foregroundStyle(.originalRed)
                            }
                            Spacer()
                            Button{
                                //賞品リスト編集バリデーションチェック
                                viewModel.editPrizeListValidate()
                                if viewModel.errCheck == false {
                                    //賞品リスト配列内容の変更処理
                                    viewModel.editPrizeListArray()
                                    
                                    //設定画面の賞品リスト配列へ代入
                                    prizeListArray = viewModel.prizeListArray
                                    
                                    withAnimation() {
                                        viewModel.isShowEditPrizeList.toggle()
                                    }
                                }
                            }label: {
                                Text("OK")
                                    .font(Font.system(size: 20))
                                    .foregroundStyle(.originalRed)
                            }
                        }
                        .font(Font.system(size: 16))
                        .padding([.horizontal, .bottom])
                    }
                    .background {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white)
                            .shadow(radius: 5)
                    }
                    .padding(.horizontal)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    
                    Spacer()
                }
                .background {
                    Color.black.opacity(0.2)
                        .edgesIgnoringSafeArea(.all)
                }
            }
        }
    }
}

#Preview {
    AddNumbersMultiplePrizeListModalView(prizeListArray: .constant([]))
}
