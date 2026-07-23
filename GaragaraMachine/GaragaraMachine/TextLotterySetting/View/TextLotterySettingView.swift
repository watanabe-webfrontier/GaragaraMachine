//  文字抽選設定
//  TextLotterySettingView.swift
//  GaragaraMachine
//
//
//

import SwiftUI
import SwiftData

struct TextLotterySettingView: View {
    //id
    var id: String = ""
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?
    //ViewModel
    @State var viewModel: TextLotterySettingViewModel
    
    //イニシャライズ
    init(id: String, modelContext: ModelContext, onCloseAll: (() -> Void)? = nil){
        self.id = id
        self.onCloseAll = onCloseAll
        _viewModel = State(wrappedValue: TextLotterySettingViewModel(id: id, modelContext: modelContext))
    }
    
    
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
                Text("文字抽選設定")
                    .foregroundColor(.originalRed)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.system(size: 18))
                
                //右側ボタン
                if id.isEmpty{
                    //表示なし
                    Text("")
                        .frame(maxWidth: 30, alignment: .trailing)
                        .padding()
                        .font(.system(size: 20))
                        .foregroundStyle(.originalRed)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    //削除ボタン
                    Button(){
                        viewModel.isDeleteAlert.toggle()
                    }label: {
                        Text("削除")
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding()
                            .font(.system(size: 20))
                            .foregroundStyle(.originalRed)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .frame(maxWidth: 70, alignment: .trailing)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .zIndex(1) // コンテンツより上に表示
            
            //抽選タイトル
            Text("抽選タイトル名")
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundStyle(.gray)
            TextField("タイトルを入力してください", text: $viewModel.title)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.originalRed, lineWidth: 1)
                )
                .textFieldStyle(.roundedBorder)
                .keyboardType(.default)
                .onChange(of: viewModel.title) {
                    if viewModel.title.count > 20 {
                        viewModel.title = String(viewModel.title.prefix(20))
                    }
                }
            
            //抽選回数
            Text("抽選回数")
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundStyle(.gray)
            TextField("回数", value: $viewModel.lotteryCount, format: .number)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.originalRed, lineWidth: 1)
                )
                .textFieldStyle(.roundedBorder)
                .frame(width: 70)
                .keyboardType(.numberPad)
                .frame(maxWidth: .infinity, alignment: .center)
                .multilineTextAlignment(TextAlignment.trailing)
                .onChange(of: viewModel.lotteryCount) {
                    if String(abs(viewModel.lotteryCount ?? 0)).count > 3 {
                        viewModel.lotteryCount = Int(String(abs(viewModel.lotteryCount!)).prefix(3))
                    }
                }
            
            //重複抽選
            Text("重複抽選")
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundStyle(.gray)
            HStack{
                Text("しない")
                    .frame(width: 50, alignment: .trailing)
                Toggle("", isOn: $viewModel.duplicateFlag)
                    .frame(width: 70, alignment: .leading)
                Text("する")
                    .frame(width: 50, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            
            //抽選文字登録
            Button(){
                viewModel.isShowAddLotteryText.toggle()
            }label: {
                Text("抽選文字追加")
                    .font(.system(size: 20))
                    .frame(maxWidth: 210, maxHeight: 50)
                    .padding(5)
                    .background(.originalRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            }
            .frame(maxWidth: 210, maxHeight: 50, alignment: .center)
            
            //除外文字登録
            Button(){
                viewModel.AddNotTextViewValidationCheck()
                if viewModel.errCheck == false {
                    viewModel.isShowAddNotText.toggle()
                }
            }label: {
                Text("除外する文字追加")
                    .font(.system(size: 20))
                    .frame(maxWidth: 210, maxHeight: 50)
                    .padding(5)
                    .background(.originalRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            }
            .frame(maxWidth: 210, maxHeight: 50, alignment: .center)
            
            Spacer()
            
            //登録・更新ボタン
            HStack{
                //OK
                Button(){
                    //登録
                    if id.isEmpty {
                        viewModel.isRegistAlert.toggle()
                    }
                    //更新
                    else {
                        viewModel.isUpdateAlert.toggle()
                    }
                }label: {
                    Text(viewModel.btnName)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.originalRed)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .font(.title.bold())
                }
            }
            
            //AdMob
            bannerView()
                .frame(height: 50)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        
        //抽選文字追加モーダル
        .sheet(isPresented: $viewModel.isShowAddLotteryText){
            AddLotteryTextModalView(lotteryTextArray: $viewModel.lotteryTextArray)
        }
        //除外文字追加モーダル
        .sheet(isPresented: $viewModel.isShowAddNotText){
            AddNotTextModalView(lotteryTextArray: $viewModel.lotteryTextArray, notTextArray: $viewModel.notTextArray)
        }
        
        //バリデーションエラー時のアラート表示
        .alert(isPresented: $viewModel.errCheck) {
            Alert(title: Text("エラー"),
                  message: Text(viewModel.errMessage),
                  dismissButton: .default(Text("OK")))  // ボタンの変更
        }
        
        //登録アラート
        .alert("", isPresented: $viewModel.isRegistAlert) {
            Button("はい") {
                //登録処理
                viewModel.regist()
                //正常登録完了時は画面閉じる
                if viewModel.errCheck == false {
                    dismiss()
                }
            }
            Button("いいえ", role: .cancel) {}
        } message: {
            Text("登録してよろしいですか？")
        }
        
        //更新アラート
        .alert("", isPresented: $viewModel.isUpdateAlert) {
            Button("はい") {
                //更新処理
                viewModel.update()
                //正常更新完了時は画面閉じる
                if viewModel.errCheck == false {
                    //親画面と小画面閉じる
                    onCloseAll?()
                }
            }
            Button("いいえ", role: .cancel) {}
        } message: {
            Text("更新を行うとこれまでの抽選結果がクリアされますがよろしいですか？")
        }
        
        //削除アラート
        .alert("", isPresented: $viewModel.isDeleteAlert) {
            Button("はい") {
                //削除処理
                viewModel.delete()
                //親画面と小画面閉じる
                onCloseAll?()
            }
            Button("いいえ", role: .cancel) {}
        } message: {
            Text("設定内容を削除しますよろしいですか？")
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: TextLotterySettingDataModel.self
    )
    
    TextLotterySettingView(id: "1", modelContext: container.mainContext)
}
