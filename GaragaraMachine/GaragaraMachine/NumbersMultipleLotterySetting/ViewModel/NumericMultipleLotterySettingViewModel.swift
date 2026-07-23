//　数字抽選（複数賞品）設定ビューモデル
//  NumericMultipleLotterySettingViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Observable
final class NumericMultipleLotterySettingViewModel {
    //id
    var id: String = ""
    //抽選タイトル
    var title: String = ""
    //抽選数字FROM
    var numFrom: Int? = nil
    //抽選数字TO
    var numTo: Int? = nil
    //重複抽選フラグ
    var duplicateFlag: Bool = false
    //出現しない数字配列
    var notNumberArray: [Int] = []
    //賞品リスト配列
    var prizeListArray: [[String:String]] = []
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?
    //登録アラート制御フラグ
    var isRegistAlert: Bool = false
    //更新アラート制御フラグ
    var isUpdateAlert: Bool = false
    //削除アラート制御フラグ
    var isDeleteAlert: Bool = false
    //出現しない数字設定制御フラグ
    var isShowAddNotNumber: Bool = false
    //賞品リスト設定制御フラグ
    var isShowPrizeListSetting: Bool = false
    //ボタン表示名称
    var btnName: String {
        if id.isEmpty{
            return "登録"
        }
        else{
            return "更新"
        }
    }
    
    //コンテンツリスト取得
    var contentListData: [ContentListDataModel] = []
    //複数賞品抽選式（数字）設定データ取得
    var settingData: [NumbersMultipleLotterySettingDataModel] = []
    //複数賞品抽選式（数字）賞品リストデータ取得
    var prizeListSettingData: [NumbersMultiplePrizeListSettingDataModel] = []
    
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
        //IDを条件に複数賞品抽選式（数字）設定データを取得
        let targetSettingData = FetchDescriptor<NumbersMultipleLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            settingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("数字抽選（複数賞品）設定データ取得エラー")
        }
        
        //IDを条件に複数賞品抽選式（数字）賞品リストデータを取得
        let targetSettingPrizeListData = FetchDescriptor<NumbersMultiplePrizeListSettingDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.prizeNo, order: .forward)]
        )
        
        do {
            prizeListSettingData = try modelContext.fetch(targetSettingPrizeListData)
        } catch {
            print("数字抽選（複数賞品）賞品リスト設定データ取得エラー")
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
        title          = settingData[0].title
        numFrom        = settingData[0].numFrom
        numTo          = settingData[0].numTo
        duplicateFlag  = settingData[0].duplicateFlag
        notNumberArray = settingData[0].notNumberCsv!.split(separator: ",").compactMap {Int($0)}
    }
    
    
    //********************************************
    //複数賞品抽選式（数字）データを変数へセット
    //********************************************
    func getSettinData(){
        title          = settingData[0].title
        numFrom        = settingData[0].numFrom
        numTo          = settingData[0].numTo
        duplicateFlag  = settingData[0].duplicateFlag
        //出現しない数字配列
        notNumberArray = settingData[0].notNumberCsv!.split(separator: ",").compactMap {Int($0)}
        
        //賞品リスト配列生成
        prizeListSettingData.enumerated().forEach {key, val in
            prizeListArray.append([
                "prizeTitle": val.prizeTitle,
                "prizeLotteryCount": String(val.prizeLotteryCount)
            ])
        } 
    }

    //********************************************
    //除外数字入力チェック
    //抽選数字(最小)、抽選数字(最大)の入力状況をチェック
    //********************************************
    func NotNumberValidateCheck(){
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
        let id = dateString + "numbersMulti"

        //出現しない数字配列をカンマ区切りの文字列へ加工
        let notNumberCsv = notNumberArray.map {String($0)}.joined(separator: ",")
       
        //複数賞品抽選式（数字）登録処理
        let DataModel = NumbersMultipleLotterySettingDataModel.init(id: id, title: title, numFrom: numFrom!, numTo: numTo!, duplicateFlag: duplicateFlag, notNumberCsv: notNumberCsv)
        modelContext.insert(DataModel)
        
        //賞品リスト登録処理
        for (key, val) in prizeListArray.enumerated() {
            let prizeListDataModel = NumbersMultiplePrizeListSettingDataModel.init(id: id, prizeNo: key + 1, prizeTitle: val["prizeTitle"]!, prizeLotteryCount: Int(val["prizeLotteryCount"] ?? "0")!)
            modelContext.insert(prizeListDataModel)
        }
        
        //コンテンツリストテーブルの登録
        let ContentDataModel = ContentListDataModel.init(id: id, type: "numbersMulti", title: title)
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
        
        //複数賞品抽選（数字）設定情報をセット
        settingData[0].title         = title
        settingData[0].numFrom       = numFrom!
        settingData[0].numTo         = numTo!
        settingData[0].duplicateFlag = duplicateFlag
        settingData[0].notNumberCsv  = notNumberArray.map {String($0)}.joined(separator: ",")
        
        //賞品リストデータの洗い替え処理
        deletePrizeListData()
        for (key, val) in prizeListArray.enumerated() {
            let prizeListDataModel = NumbersMultiplePrizeListSettingDataModel.init(id: id, prizeNo: key + 1, prizeTitle: val["prizeTitle"]!, prizeLotteryCount: Int(val["prizeLotteryCount"] ?? "0")!)
            modelContext.insert(prizeListDataModel)
        }
        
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
        let targetSettingData = FetchDescriptor<NumbersMultipleLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        if let deleteSettingData = try? modelContext.fetch(targetSettingData) {
            deleteSettingData.forEach{val in
                modelContext.delete(val)
            }
            try? modelContext.save()
        }
        
        //対象の賞品リストを削除
        deletePrizeListData()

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
    //賞品リスト削除処理
    //********************************************
    private func deletePrizeListData() {
        //対象IDの賞品リストを全て取得
        let descriptor = FetchDescriptor<NumbersMultiplePrizeListSettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        //抽選結果をループ処理にて全て削除
        if let results = try? modelContext.fetch(descriptor) {
            results.forEach{val in
                modelContext.delete(val)
            }
        }
    }

    //********************************************
    //抽選結果削除処理
    //********************************************
    func deleteResultData() {
         //対象IDの抽選結果を全て取得
         let descriptor = FetchDescriptor<NumbersMultipleResultDataModel>(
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
        if Int(numTo) <= 0 || Int(numTo) >= 10000 {
            errCheck = true
            errMessage += "抽選数字(最大)を1〜9999で入力してください。\n"
        }
        
        //抽選数字FROM TO
        if numFrom > numTo {
            errCheck = true
            errMessage += "抽選数字(最小)が抽選数字(最大)より大きいです。\n"
        }
        
        //賞品リスト登録チェック
        if prizeListArray.isEmpty {
            errCheck = true
            errMessage += "賞品リストに1つ以上の賞品を追加してください。\n"
        }
        
        //抽選回数チェック（重複なしの場合）
        if duplicateFlag == false {
            let maxCount = numTo - notNumberArray.count
            prizeListArray.enumerated().forEach {key, val in
                if maxCount < Int(val["prizeLotteryCount"] ?? "0")!{
                    errCheck = true
                    errMessage += "賞品名「\(val["prizeTitle"] ?? "")」の抽選回数を\(maxCount)回以内で設定してください。\n"
                }
            }
        }
        
        //抽選回数チェック（重複ありの場合）
        if duplicateFlag == true {
            prizeListArray.enumerated().forEach {key, val in
                if 100 < Int(val["prizeLotteryCount"] ?? "0")!{
                    errCheck = true
                    errMessage += "賞品名「\(val["prizeTitle"] ?? "")」の抽選回数を100回以内で設定してください。\n"
                }
            }
        }
    }
    
    //*******************************//
    //賞品リスト画面遷移バリデーションチェック
    //*******************************//
    func prizeListViewValidationCheck(){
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
        if (numFrom != 0 && numTo != 0) && (numFrom > numTo) {
            errCheck = true
            errMessage += "抽選数字(最小)が抽選数字(最大)より大きいです。\n"
        }
    }
}
