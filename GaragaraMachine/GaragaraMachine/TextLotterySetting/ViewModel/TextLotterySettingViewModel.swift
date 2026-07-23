//  文字抽選設定ビューモデル
//  TextLotterySettingViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData
import SwiftUI

@Observable
final class TextLotterySettingViewModel {
    //id
    var id: String = ""
    //抽選タイトル
    var title: String = ""
    //抽選回数
    var lotteryCount: Int? = nil
    //抽選文字配列
    var lotteryTextArray: [String] = []
    //除外文字配列
    var notTextArray: [String] = []
    //重複抽選フラグ
    var duplicateFlag: Bool = false
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""
    //抽選文字追加モーダル制御
    var isShowAddLotteryText: Bool = false
    //除外文字追加モーダル制御
    var isShowAddNotText: Bool = false
    //ボタン表示名称
    var btnName: String {
        if id.isEmpty{
            return "登録"
        }
        else{
            return "更新"
        }
    }
    //登録アラート
    var isRegistAlert: Bool = false
    //更新アラート
    var isUpdateAlert: Bool = false
    //削除アラート
    var isDeleteAlert: Bool = false
    //抽選文字のインデックス
    var selectIndex: Int? = nil
    //出現しない文字削除アラート
    var isDeleteNotTextAlert: Bool = false
    //親画面と小画面閉じる
    var onCloseAll: (() -> Void)?
    //コンテンツリスト取得
    var contentListData: [ContentListDataModel] = []
    //文字抽選設定データ取得
    var settingData: [TextLotterySettingDataModel] = []
    //文字抽選設定(抽選文字)データ取得
    var settingTextData: [TextLotterySettingTextDataModel] = []
    //文字抽選設定(除外文字)データ取得
    var settingNotTextData: [TextLotterySettingNotTextDataModel] = []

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
        //IDを条件に文字抽選設定データを取得
        let targetSettingData = FetchDescriptor<TextLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            settingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("文字抽選設定データ取得エラー")
        }
        
        //IDを条件に文字抽選設定(抽選文字)データ取得
        let targetSettingTextData = FetchDescriptor<TextLotterySettingTextDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.no, order: .forward)]
        )
        
        do {
            settingTextData = try modelContext.fetch(targetSettingTextData)
        } catch {
            print("文字抽選設定（抽選文字）データ取得エラー")
        }

        //IDを条件に文字抽選設定(除外文字)データ取得
        let targetSettingNotTextData = FetchDescriptor<TextLotterySettingNotTextDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.no, order: .forward)]
        )
        
        do {
            settingNotTextData = try modelContext.fetch(targetSettingNotTextData)
        } catch {
            print("文字抽選設定（除外文字）データ取得エラー")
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
        lotteryCount  = settingData[0].lotteryCount
        duplicateFlag = settingData[0].duplicateFlag
        
        settingTextData.enumerated().forEach {key1, val1 in
            lotteryTextArray.append(val1.lotteryText)
        }

        settingNotTextData.enumerated().forEach {key2, val2 in
            notTextArray.append(val2.notText)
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
         let id = dateString + "text"
        
         //文字抽選式登録処理
         let DataModel = TextLotterySettingDataModel.init(id: id, title: title, lotteryCount: lotteryCount!, duplicateFlag: duplicateFlag)
         modelContext.insert(DataModel)
        
         //抽選文字登録処理
         lotteryTextArray.enumerated().forEach {key, val in
             let textDataModel = TextLotterySettingTextDataModel.init(id: id, no: key + 1, lotteryText: val)
             modelContext.insert(textDataModel)
         }
        
         //除外文字登録処理
         notTextArray.enumerated().forEach {key, val in
             let notDataModel = TextLotterySettingNotTextDataModel.init(id: id, no: key + 1, notText: val)
             modelContext.insert(notDataModel)
         }
        
         //コンテンツリストテーブルの登録
         let ContentDataModel = ContentListDataModel.init(id: id, type: "text", title: title)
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
        
         //抽選文字の洗い替え処理
         deleteTextData()
         lotteryTextArray.enumerated().forEach {key, val in
             let textDataModel = TextLotterySettingTextDataModel.init(id: id, no: key + 1, lotteryText: val)
             modelContext.insert(textDataModel)
         }
        
         //除外文字の洗い替え処理
         deleteNotTextData()
         notTextArray.enumerated().forEach {key, val in
             let notDataModel = TextLotterySettingNotTextDataModel.init(id: id, no: key + 1, notText: val)
             modelContext.insert(notDataModel)
         }
        
         //文字抽選式設定情報をセット
         settingData[0].title         = title
         settingData[0].lotteryCount  = lotteryCount!
         settingData[0].duplicateFlag = duplicateFlag
        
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
         let targetSettingData = FetchDescriptor<TextLotterySettingDataModel>(
             predicate: #Predicate {$0.id == id}
         )
         if let deleteSettingData = try? modelContext.fetch(targetSettingData) {
             deleteSettingData.forEach{val in
                 modelContext.delete(val)
             }
         }
        
         //抽選文字の削除処理
         deleteTextData()
        
         //除外文字の削除処理
         deleteNotTextData()
        
         //対象のコンテンツリストデータを取得
         let targetContentListData = FetchDescriptor<ContentListDataModel>(
             predicate: #Predicate {$0.id == id}
         )
         if let deleteContentListData = try? modelContext.fetch(targetContentListData) {
             deleteContentListData.forEach{val in
                 modelContext.delete(val)
             }
         }
        
         try? modelContext.save()
        
         //抽選結果をクリア（削除）
         deleteResultData()
    }
    
    //********************************************
    //抽選文字削除処理
    //********************************************
    private func deleteTextData() {
         //対象IDの抽選文字を全て取得
         let descriptor = FetchDescriptor<TextLotterySettingTextDataModel>(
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
    //除外文字削除処理
    //********************************************
    private func deleteNotTextData() {
         //対象IDの抽選文字を全て取得
         let descriptor = FetchDescriptor<TextLotterySettingNotTextDataModel>(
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
    private func deleteResultData() {
         //対象IDの抽選結果を全て取得
         let descriptor = FetchDescriptor<TextLotteryResultDataModel>(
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
    public func validate() {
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
        
        //抽選回数（半角数字）
        let lotteryCount = lotteryCount ?? 0
        if Int(lotteryCount) <= 0 {
            errCheck = true
            errMessage += "抽選回数を1回以上で入力してください。\n"
        }
        
        //重複ありの場合、抽選回数は100回を超える場合はエラー
        if duplicateFlag {
            if 100 < lotteryCount {
                errCheck = true
                errMessage += "抽選回数を100回以内で設定してください。\n"
            }
        }
        
        //重複なしの場合、抽選文字数から除外文字数を除いた個数が、抽選回数未満の場合はエラー
         if !duplicateFlag {
             if lotteryTextArray.count - notTextArray.count < lotteryCount {
                 errCheck = true
                 errMessage += "抽選文字(抽選対象)の登録数は、抽選回数以上登録してください。\n"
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

