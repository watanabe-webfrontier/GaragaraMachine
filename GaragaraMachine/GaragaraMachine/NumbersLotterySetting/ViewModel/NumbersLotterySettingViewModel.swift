//  数字抽選設定画面ビューモデル
//  NumbersLotterySettingViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Observable
final class NumbersLotterySettingViewModel {
    //id
    var id: String = ""
    //抽選タイトル
    var title: String = ""
    //抽選数字FROM
    var numFrom: Int? = nil
    //抽選数字TO
    var numTo: Int? = nil
    //抽選回数
    var lotteryCount: Int? = nil
    //重複抽選フラグ
    var duplicateFlag: Bool = false
    //出現しない数字
    var notNumber: [Int] = []
    //選択した出現しない数字のインデックス
    var selectIndex: Int? = nil
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""
    //出現しない数字
    var inputNotNumber: Int? = nil
    //ボタン表示名称
    var btnName: String {
        if id.isEmpty{
            return "登録"
        }
        else{
            return "更新"
        }
    }
    //登録アラート制御フラグ
    var isRegistAlert: Bool = false
    //更新アラート制御フラグ
    var isUpdateAlert: Bool = false
    //削除アラート制御フラグ
    var isDeleteAlert: Bool = false
    //出現しない数字削除アラート制御フラグ
    var isDeleteNotNumberAlert: Bool = false
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?
    //数字抽選設定データ
    var settingData: [NumbersLotterySettingDataModel] = []
    //コンテンツリスト取得
    var contentListData: [ContentListDataModel] = []
    //モデルコンテキスト
    let modelContext: ModelContext

    //イニシャライズ
    init(id: String, modelContext: ModelContext, onCloseAll: (() -> Void)? = nil){
        self.id = id
        self.modelContext = modelContext
        self.onCloseAll = onCloseAll
        
        if !id.isEmpty{
            //DBデータ取得
            RetrieveData()
        }
    }
    
    
    //********************************************
    //DBデータ取得
    //********************************************
    func RetrieveData(){
         //IDを条件に数字抽選設定データを取得
         let targetSettingData = FetchDescriptor<NumbersLotterySettingDataModel>(
             predicate: #Predicate {$0.id == id}
         )
        
        do {
            settingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("数字抽選設定データ取得エラー")
        }
        
        //IDを条件にコンテンツリストデータを取得
        let targetContentListData = FetchDescriptor<ContentListDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            contentListData = try modelContext.fetch(targetContentListData)
        } catch {
            print("コンテンツリストデータ取得エラー")
        }
        
        //取得した数字抽選データを各変数へセットして画面へ表示する
        title         = settingData[0].title
        numFrom       = settingData[0].numFrom
        numTo         = settingData[0].numTo
        lotteryCount  = settingData[0].lotteryCount
        duplicateFlag = settingData[0].duplicateFlag
        notNumber     = settingData[0].notNumberCsv!.split(separator: ",").compactMap {Int($0)}
    }

    //********************************************
    //登録処理
    //********************************************
    func regist(){
         //バリデーションチェック
         validate()
         //エラー時は処理終了
         if errCheck == true {
             return
         }
        
         //IDの生成
         let now = Date()
         let formatter = DateFormatter()
         formatter.dateFormat = "yyyyMMddHHmmss"
         let dateString = formatter.string(from: now)
         let id = dateString + "numbers"
        
         //出現しない数字配列をカンマ区切りの文字列へ加工
         let notNumberCsv = notNumber.map {String($0)}.joined(separator: ",")
        
         //数字抽選式登録処理
         let DataModel = NumbersLotterySettingDataModel.init(id: id, title: title, numFrom: numFrom!, numTo: numTo!, lotteryCount: lotteryCount!, duplicateFlag: duplicateFlag, notNumberCsv: notNumberCsv)
         modelContext.insert(DataModel)
        
         //コンテンツリストテーブルの登録
         let ContentDataModel = ContentListDataModel.init(id: id, type: "numbers", title: title)
         modelContext.insert(ContentDataModel)
    }
    
    //********************************************
    //更新処理
    //********************************************
    func update(){
         //バリデーションチェック
         validate()
         //エラー時は処理終了
         if errCheck == true {
             return
         }
        
         //数字抽選式設定情報をセット
         settingData[0].title         = title
         settingData[0].numFrom       = numFrom!
         settingData[0].numTo         = numTo!
         settingData[0].lotteryCount  = lotteryCount!
         settingData[0].duplicateFlag = duplicateFlag
         settingData[0].notNumberCsv  = notNumber.map {String($0)}.joined(separator: ",")
        
         //コンテンツリストデータ情報をセット
         contentListData[0].title = title
        
         //更新処理
         try? modelContext.save()
        
         //抽選結果をクリア（削除）
         deleteResultData()
    }
    
    //********************************************
    //削除処理
    //********************************************
    func delete(){
         //対象の設定情報を取得
         let targetSettingData = FetchDescriptor<NumbersLotterySettingDataModel>(
             predicate: #Predicate {$0.id == id}
         )
         if let deleteSettingData = try? modelContext.fetch(targetSettingData) {
             deleteSettingData.forEach{val in
                 modelContext.delete(val)
             }
             try? modelContext.save()
         }
        
         //対象のコンテンツリストデータを取得
         let targetContentListData = FetchDescriptor<ContentListDataModel>(
             predicate: #Predicate {$0.id == id}
         )
         if let deleteContentListData = try? modelContext.fetch(targetContentListData) {
             deleteContentListData.forEach{val in
                 modelContext.delete(val)
             }
             try? modelContext.save()
         }
        
         //抽選結果をクリア（削除）
         deleteResultData()
    }
    
    //********************************************
    //抽選結果削除処理
    //********************************************
    func deleteResultData() {
         //対象IDの抽選結果を全て取得
         let descriptor = FetchDescriptor<NumbersLotteryResultDataModel>(
             predicate: #Predicate {$0.id == id}
         )
        
         //抽選結果をループ処理にて全て削除
         if let results = try? modelContext.fetch(descriptor) {
             results.forEach{val in
                 modelContext.delete(val)
             }
             try? modelContext.save()
         }
    }
    
    //*******************************//
    //バリデーションチェック
    //*******************************//
    public func validate(){
         //初期化
         errCheck = false
         errMessage = ""
         var lotteryCountCheck = false
        
         //タイトル入力チェック
         if title.isEmpty {
             errCheck = true
             errMessage += "タイトルを入力してください。\n"
         }
         //タイトル文字数チェック
         if title.count > 20 {
             errCheck = true
             errMessage += "タイトルは20文字以内で入力してください。\n"
         }
        
         //抽選数字FROM（半角数字）
         let numFrom = numFrom ?? 0
         if Int(numFrom) <= 0 {
             errCheck = true
             errMessage += "抽選数字(最小)を1以上で入力してください。\n"
         }
        
         //抽選数字TO（半角数字）
         let numTo = numTo ?? 0
         if Int(numTo) <= 0 || Int(numTo) >= 10000{
             lotteryCountCheck = true
             errCheck = true
             errMessage += "抽選数字(最大)を1〜9999で入力してください。\n"
         }
        
         //抽選数字FROM TO
         if numFrom > numTo {
             errCheck = true
             errMessage += "抽選数字(最小)が抽選数字(最大)より大きいです。\n"
         }
        
         //抽選回数（半角数字）
         let lotteryCount = lotteryCount ?? 0
         if Int(lotteryCount) <= 0 {
             lotteryCountCheck = true
             errCheck = true
             errMessage += "抽選回数を1回以上で入力してください。\n"
         }
        
         //抽選回数(重複抽選なし)　最大抽選回数はnumToから出現しない数字の個数を引いた数
         if duplicateFlag == false && lotteryCountCheck == false {
             let maxCount = numTo - notNumber.count
            
             if lotteryCount > 100 {
                 errCheck = true
                 errMessage += "抽選回数を100回以内で設定してください。\n"
             }
             else if maxCount < Int(lotteryCount) {
                 errCheck = true
                 errMessage += "抽選回数を\(maxCount)回以内で設定してください。\n"
             }
         }
         //抽選回数(重複抽選あり)　最大抽選回数は100回以内
         if duplicateFlag == true && lotteryCountCheck == false {
             if 100 < Int(lotteryCount) {
                 errCheck = true
                 errMessage += "抽選回数は100回以内で入力してください。\n"
             }
         }
        
         //出現しない数字（抽選数字範囲内であること）
         if !(numFrom == 0) && !(numTo == 0) {
             var notNumberCheck: Bool = false
             notNumber.forEach { (num) in
                 if !notNumberCheck && (num < numFrom || num > numTo) {
                     notNumberCheck = true
                     errCheck = true
                     errMessage += "除外する数字に抽選数字範囲外があります。\n"
                 }
             }
         }
    }
    
    //*******************************//
    //出現しない数字設定バリデーションチェック
    //*******************************//
    public func notInputNumberValidate(){
         //初期化
         errCheck = false
         errMessage = ""
        
         //抽選数字FROM（半角数字）
         let numFrom = numFrom ?? 0
         if Int(numFrom) <= 0 {
             errCheck = true
             errMessage += "抽選数字(最小)を1以上で入力してください。\n"
         }
        
         //抽選数字TO（半角数字）
         let numTo = numTo ?? 0
         if Int(numTo) <= 0 || Int(numTo) >= 10000 {
             errCheck = true
             errMessage += "抽選数字(最大)を1〜9999で入力してください。\n"
         }
        
         //抽選数字FROM TO
         if numFrom > numTo && errCheck == false{
             errCheck = true
             errMessage += "抽選数字(最小)が抽選数字(最大)より大きいです。\n"
         }
        
         //出現しない数字のチェック
         if errCheck == false {
             //出現しない数字が、抽選数字FROM～TOの範囲内か判定
             if numFrom > inputNotNumber! || inputNotNumber! > numTo {
                 errCheck = true
                 errMessage += "抽選数字(最小)～(最大)の範囲内で設定してください。\n"
             }
            
             //出現しない数字重複登録確認
             notNumber.forEach{val in
                 if inputNotNumber == val {
                     errCheck = true
                     errMessage += "既に登録されている番号です。\n"
                 }
             }
             
             //抽選数字TOから、出現しない数字を除いて残りが１個の場合はエラー
             if (numTo - notNumber.count) == 1 {
                 errCheck = true
                 errMessage += "全ての抽選数字を出現しない設定にすることはできません。\n"
             }
             
             //出現しない数字の最大数50個まで
             if notNumber.count == 50 {
                 errCheck = true
                 errMessage += "出現しない数字の設定は50個を超えて設定することはできません。\n"
             }
         }
    }
}
