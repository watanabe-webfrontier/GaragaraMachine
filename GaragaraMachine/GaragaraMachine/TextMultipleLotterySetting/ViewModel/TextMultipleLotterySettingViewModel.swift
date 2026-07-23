//　文字抽選（複数賞品）設定ビューモデル
//  TextMultipleLotterySettingViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Observable
final class TextMultipleLotterySettingViewModel {
    //id
    var id: String = ""
    //抽選タイトル
    var title: String = ""
    //重複抽選フラグ
    var duplicateFlag: Bool = false
    //賞品リスト配列
    var prizeListArray: [[String:String]] = []
    //抽選文字配列
    var lotteryTextArray: [String] = []
    //除外文字配列
    var notTextArray: [String] = []
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""

    //登録アラート制御フラグ
    var isRegistAlert: Bool = false
    //更新アラート制御フラグ
    var isUpdateAlert: Bool = false
    //削除アラート制御フラグ
    var isDeleteAlert: Bool = false
    //抽選文字設定制御フラグ
    var isShowAddLotteryText: Bool = false
    //出現しない文字設定制御フラグ
    var isShowAddNotText: Bool = false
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
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?

    //コンテンツリスト取得
    var contentListData: [ContentListDataModel] = []
    //複数賞品抽選式（文字）設定データ取得
    var settingData: [TextMultipleLotterySettingDataModel] = []
    //複数賞品抽選式（文字）賞品リストデータ取得
    var prizeListSettingData: [TextMultiplePrizeListSettingDataModel] = []
    //複数賞品抽選式（文字）抽選文字データ取得
    var lotteryTextSettingData: [TextMultipleLotteryTextSettingDataModel] = []
    //複数賞品抽選式（文字）除外文字データ取得
    var notTextSettingData: [TextMultipleNotTextSettingDataModel] = []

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
        //IDを条件に複数賞品抽選式（文字）設定データを取得
        let targetSettingData = FetchDescriptor<TextMultipleLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            settingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("文字抽選（複数賞品）設定データ取得エラー")
        }
        
        //IDを条件に複数賞品抽選式（文字）賞品リストデータを取得
        let targetPrizeListSettingData = FetchDescriptor<TextMultiplePrizeListSettingDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.prizeNo, order: .forward)]
        )
        
        do {
            prizeListSettingData = try modelContext.fetch(targetPrizeListSettingData)
        } catch {
            print("文字抽選（複数賞品）賞品リスト設定データ取得エラー")
        }

        //IDを条件に複数賞品抽選式（文字）抽選文字データを取得
        let targetLotteryTextSettingData = FetchDescriptor<TextMultipleLotteryTextSettingDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.no, order: .forward)]
        )
        
        do {
            lotteryTextSettingData = try modelContext.fetch(targetLotteryTextSettingData)
        } catch {
            print("文字抽選（複数賞品）抽選文字設定データ取得エラー")
        }

        //IDを条件に複数賞品抽選式（文字）除外文字データを取得
        let targetNotTextSettingData = FetchDescriptor<TextMultipleNotTextSettingDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.no, order: .forward)]
        )
        
        do {
            notTextSettingData = try modelContext.fetch(targetNotTextSettingData)
        } catch {
            print("文字抽選（複数賞品）除外文字設定データ取得エラー")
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
        
        //取得した文字抽選データを各変数へセットして画面へ表示する
        title         = settingData[0].title
        duplicateFlag = settingData[0].duplicateFlag
        
        //抽選文字リスト配列生成
        lotteryTextSettingData.enumerated().forEach {key1, val1 in
            lotteryTextArray.append(val1.lotteryText)
        }
        //除外文字リスト配列生成
        notTextSettingData.enumerated().forEach {key2, val2 in
            notTextArray.append(val2.notText)
        }
        //賞品リスト配列生成
        prizeListSettingData.enumerated().forEach {key, val in
            prizeListArray.append([
                "prizeTitle": val.prizeTitle,
                "prizeLotteryCount": String(val.prizeLotteryCount)
            ])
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
        let id = dateString + "textMulti"

        //複数賞品抽選式（文字）登録処理
        let DataModel = TextMultipleLotterySettingDataModel.init(id: id, title: title, duplicateFlag: duplicateFlag)
        modelContext.insert(DataModel)
        
        //賞品リスト登録処理
        for (key, val) in prizeListArray.enumerated() {
            let prizeListDataModel = TextMultiplePrizeListSettingDataModel.init(id: id, prizeNo: key + 1, prizeTitle: val["prizeTitle"]!, prizeLotteryCount: Int(val["prizeLotteryCount"] ?? "0")!)
            modelContext.insert(prizeListDataModel)
        }

        //抽選文字登録処理
        lotteryTextArray.enumerated().forEach {key, val in
            let textDataModel = TextMultipleLotteryTextSettingDataModel.init(id: id, no: key + 1, lotteryText: val)
            modelContext.insert(textDataModel)
        }

        //除外文字登録処理
        notTextArray.enumerated().forEach {key, val in
            let notDataModel = TextMultipleNotTextSettingDataModel.init(id: id, no: key + 1, notText: val)
            modelContext.insert(notDataModel)
        }
        
        //コンテンツリストテーブルの登録
        let ContentDataModel = ContentListDataModel.init(id: id, type: "textMulti", title: title)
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
        
        //複数賞品抽選（文字）設定情報をセット
        settingData[0].title         = title
        settingData[0].duplicateFlag = duplicateFlag
        
        //賞品リストデータの洗い替え処理
        deletePrizeListData()
        for (key, val) in prizeListArray.enumerated() {
            let prizeListDataModel = TextMultiplePrizeListSettingDataModel.init(id: id, prizeNo: key + 1, prizeTitle: val["prizeTitle"]!, prizeLotteryCount: Int(val["prizeLotteryCount"] ?? "0")!)
            modelContext.insert(prizeListDataModel)
        }

        //抽選文字の洗い替え処理
        deleteLotteryTextData()
        lotteryTextArray.enumerated().forEach {key, val in
            let textDataModel = TextMultipleLotteryTextSettingDataModel.init(id: id, no: key + 1, lotteryText: val)
            modelContext.insert(textDataModel)
        }

        //除外文字の洗い替え処理
        deleteNotTextData()
        notTextArray.enumerated().forEach {key, val in
            let notDataModel = TextMultipleNotTextSettingDataModel.init(id: id, no: key + 1, notText: val)
            modelContext.insert(notDataModel)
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
        let targetSettingData = FetchDescriptor<TextMultipleLotterySettingDataModel>(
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

        //対象の抽選文字を削除
        deleteLotteryTextData()

        //対象の除外文字を削除
        deleteNotTextData()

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
        let descriptor = FetchDescriptor<TextMultiplePrizeListSettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        //ループ処理にて全て削除
        if let results = try? modelContext.fetch(descriptor) {
            results.forEach{val in
                modelContext.delete(val)
            }
        }
    }

    //********************************************
    //抽選文字削除処理
    //********************************************
    private func deleteLotteryTextData() {
        //対象IDの賞品リストを全て取得
        let descriptor = FetchDescriptor<TextMultipleLotteryTextSettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        //ループ処理にて全て削除
        if let results = try? modelContext.fetch(descriptor) {
            results.forEach{val in
                modelContext.delete(val)
            }
        }
    }

    //********************************************
    //除外文字削除処理
    //********************************************
    private func deleteNotTextData() {
        //対象IDの賞品リストを全て取得
        let descriptor = FetchDescriptor<TextMultipleNotTextSettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        //ループ処理にて全て削除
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
          let descriptor = FetchDescriptor<TextMultipleLotteryResultDataModel>(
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
        
        //抽選文字入力チェック
        if lotteryTextArray.isEmpty {
            errCheck = true
            errMessage += "抽選文字を入力してください。\n"
        }
        
        //賞品リスト登録チェック
        if prizeListArray.isEmpty {
            errCheck = true
            errMessage += "賞品リストに1つ以上の賞品を追加してください。\n"
        }
        
        //抽選回数チェック(重複抽選なし)
        if duplicateFlag == false {
            let maxCount = lotteryTextArray.count - notTextArray.count
            prizeListArray.enumerated().forEach {key, val in
                if maxCount < Int(val["prizeLotteryCount"] ?? "0")!{
                    errCheck = true
                    errMessage += "賞品名「\(val["prizeTitle"] ?? "")」の抽選回数を\(maxCount)回以内で設定してください。\n"
                }
            }
        }
        
        //抽選回数チェック(重複抽選あり)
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
    //出現しない文字設定画面遷移バリデーションチェック
    //*******************************//
    func AddNotTextViewValidationCheck(){
        //初期化
        errCheck = false
        errMessage = ""
        
        //抽選文字入力チェック
        if lotteryTextArray.isEmpty {
            errCheck = true
            errMessage += "抽選文字の登録がありません。\n"
        }
    }
}
