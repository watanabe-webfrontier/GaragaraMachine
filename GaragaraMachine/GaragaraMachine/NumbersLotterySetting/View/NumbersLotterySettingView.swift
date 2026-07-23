//  数字抽選設定画面
//  NumbersLotterySettingView.swift
//  GaragaraMachine
//
//
//

import SwiftUI
import SwiftData

struct NumbersLotterySettingView: View {
    //id
    var id: String = ""
    //閉じる為のdismisを取得
    @Environment(\.dismiss) private var dismiss
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?
    //ViewModel
    @State var viewModel: NumbersLotterySettingViewModel
    //イニシャライズ
    init(id: String, modelContext: ModelContext, onCloseAll: (() -> Void)? = nil){
        self.id = id
        self.onCloseAll = onCloseAll
        _viewModel = State(wrappedValue: NumbersLotterySettingViewModel(id: id, modelContext: modelContext))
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
                .frame(maxWidth: 70, alignment: .leading)
                
                //タイトル
                Text("数字抽選設定")
                    .foregroundColor(.originalRed)
                    .frame(maxWidth: .infinity)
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
                    .frame(maxWidth:70, alignment: .trailing)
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
            
            //出現しない数字設定
            Text("除外する数字設定")
                .frame(maxWidth: .infinity, alignment: .center)
                .foregroundStyle(.gray)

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
                            //バリデーション
                            viewModel.notInputNumberValidate()
                            if viewModel.errCheck == false {
                                //リスト追加
                                viewModel.notNumber.append(viewModel.inputNotNumber!)
                                viewModel.inputNotNumber = nil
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
                ForEach(viewModel.notNumber.indices, id: \.self){index in
                    HStack{
                        Button(){
                            viewModel.isDeleteNotNumberAlert.toggle()
                            viewModel.selectIndex = index
                         }label: {
                            Image(systemName: "trash.fill")
                                .font(Font.title2)
                                .foregroundStyle(.originalRed)
                                .frame(maxWidth: 3, alignment: .leading)
                        }
                        .buttonStyle(.plain)
                        
                        Spacer()
                        Text("\(viewModel.notNumber[index])")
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
                
                //出現しない数字削除アラート
                .alert("", isPresented: $viewModel.isDeleteNotNumberAlert) {
                    Button("はい") {
                        //リスト削除
                        viewModel.notNumber.remove(at: viewModel.selectIndex!)
                    }
                    Button("いいえ", role: .cancel) {}
                } message: {
                    Text("選択した出現しない数字設定を削除しますよろしいですか？")
                }
            }
            
            //AdMob
            bannerView()
                .frame(height: 50)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: NumbersLotterySettingDataModel.self
    )
    
    NumbersLotterySettingView(id: "1", modelContext: container.mainContext)
}
