//  数字抽選（複数賞品）設定
//  NumbersMultipleLotterySettingView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct NumbersMultipleLotterySettingView: View {
    //id
    var id: String = ""
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?
    //ViewModel
    @State var viewModel: NumericMultipleLotterySettingViewModel
    //イニシャライズ
    init(id: String, modelContext: ModelContext, onCloseAll: (() -> Void)? = nil){
        self.id = id
        self.onCloseAll = onCloseAll
        _viewModel = State(wrappedValue: NumericMultipleLotterySettingViewModel(id: id, modelContext: modelContext))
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
                Text("数字抽選（複数賞品）設定")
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
            
            //抽選数字
            Text("抽選数字")
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundStyle(.gray)
            HStack{
                TextField("最小", value: $viewModel.numFrom, format: .number)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.originalRed, lineWidth: 1)
                    )
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 70)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(TextAlignment.trailing)
                    .onChange(of: viewModel.numFrom) {
                        if String(abs(viewModel.numFrom ?? 0)).count > 4 {
                            viewModel.numFrom = Int(String(abs(viewModel.numFrom!)).prefix(4))
                        }
                    }
                Text("～")
                TextField("最大", value: $viewModel.numTo, format: .number)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.originalRed, lineWidth: 1)
                    )
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 70)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(TextAlignment.trailing)
                    .onChange(of: viewModel.numTo) {
                        if String(abs(viewModel.numTo ?? 0)).count > 4 {
                            viewModel.numTo = Int(String(abs(viewModel.numTo!)).prefix(4))
                        }
                    }
            }
            .frame(maxWidth: .infinity, alignment: .center)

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

            //除外数字設定
            Button(){
                //除外数字入力チェック
                viewModel.NotNumberValidateCheck()
                if viewModel.errCheck == false {
                    viewModel.isShowAddNotNumber.toggle()
                }
            }label: {
                Text("除外する数字設定")
                    .font(.system(size: 20))
                    .frame(maxWidth: 210, maxHeight: 50)
                    .padding(5)
                    .background(.originalRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
            }
            .frame(maxWidth: 210, maxHeight: 50, alignment: .center)

            //賞品リスト設定
            Button(){
                //賞品リスト画面遷移バリデーションチェック
                viewModel.prizeListViewValidationCheck()
                if viewModel.errCheck == false {
                    viewModel.isShowPrizeListSetting.toggle()
                }
            }label: {
                Text("賞品リスト設定")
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
        .onAppear {
            //IDがセットされている場合、取得した複数賞品抽選式（数字）データを各変数へセットして画面へ表示する
            if !self.id.isEmpty {
                viewModel.getSettinData()
            }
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

        //出現しない数字追加モーダル
        .sheet(isPresented: $viewModel.isShowAddNotNumber){
            AddNumbersMultipleNotNumberModalView(numFrom: viewModel.numFrom, numTo: viewModel.numTo, notNumberArray: $viewModel.notNumberArray)
        }
        //賞品リスト設定モーダル
        .sheet(isPresented: $viewModel.isShowPrizeListSetting){
            AddNumbersMultiplePrizeListModalView(numFrom: viewModel.numFrom!, numTo: viewModel.numTo!, duplicateFlag: viewModel.duplicateFlag, prizeListArray: $viewModel.prizeListArray, notNumberArray: viewModel.notNumberArray)
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: NumbersMultipleLotterySettingDataModel.self
    )
    
    NumbersMultipleLotterySettingView(id: "1", modelContext: container.mainContext)
}
