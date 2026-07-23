//  文字抽選結果画面ビューモデル
//  TextLotteryResultViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Observable
final class TextLotteryResultViewModel{
    //id
    var id: String = ""
    //タイトル
    var title: String = ""
    //文字抽選設定画面制御
    var isTextLotterySettingView: Bool = false
    //抽選アイテム
    var items: [[String:String]] = []
    var itemsTemp: [[String:String]] = []
    //抽選回数
    var lotteryCount: Int = 0
    //現在の抽選回数
    var resultCount: Int = 0

    //文字抽選設定データ取得変数
    var TextLotterySettingData: [TextLotterySettingDataModel] = []
    //文字抽選設定（抽選文字）データ取得変数
    var TextLotterySettingTextData: [TextLotterySettingTextDataModel] = []
    //文字抽選設定（除外文字）データ取得変数
    var TextLotterySettingNotTextData: [TextLotterySettingNotTextDataModel] = []
    //文字抽選結果データ取得
    var TextLotteryResultData: [TextLotteryResultDataModel] = []
    
    //抽選アニメーション制御フラグ
    var isLotteryAnimating: Bool = false
    //抽選結果表示制御フラグ
    var isLotteryResult: Bool = false
    //リセットアラート制御フラグ
    var isResetAlert: Bool = false

    //モデルコンテキスト
    let modelContext: ModelContext
    
    //イニシャライズ
    init(id: String, modelContext: ModelContext){
        self.id = id
        self.modelContext = modelContext
        //DBデータ取得
        RetrieveData()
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
            TextLotterySettingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("文字抽選設定データ取得エラー")
        }
        
        //IDを条件に文字抽選設定（抽選文字）データを取得
        let targetSettingTextData = FetchDescriptor<TextLotterySettingTextDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.no, order: .forward)]
        )
        
        do {
            TextLotterySettingTextData = try modelContext.fetch(targetSettingTextData)
        } catch {
            print("文字抽選設定（抽選文字）データ取得エラー")
        }

        //IDを条件に文字抽選設定（除外文字）データを取得
        let targetSettingNotTextData = FetchDescriptor<TextLotterySettingNotTextDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.no, order: .forward)]
        )
        
        do {
            TextLotterySettingNotTextData = try modelContext.fetch(targetSettingNotTextData)
        } catch {
            print("文字抽選設定（除外文字）データ取得エラー")
        }

        //IDを条件に数字抽選結果データを取得(抽選番号昇順)
        let targetResultData = FetchDescriptor<TextLotteryResultDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            TextLotteryResultData = try modelContext.fetch(targetResultData)
        } catch {
            print("文字抽選結果データ取得エラー")
        }
    }

    //********************************************
    //文字抽選結果データ取得　抽選アイテム一覧配列を取得
    //********************************************
    func getLotteryResultData() {
        //タイトル
        title = TextLotterySettingData.first!.title
        //抽選回数
        lotteryCount = TextLotterySettingData.first!.lotteryCount
        //現在の抽選回数
        resultCount = TextLotteryResultData.count
        //画面表示用抽選結果一覧配列を取得
        items = getItems()
    }
    
    //********************************************
    //画面表示用抽選結果一覧配列を取得
    //********************************************
    public func getItems() -> [[String:String]]{
        //文字抽選結果データから画面表示用抽選結果一覧配列を作成
        TextLotteryResultData.forEach { (data) in
            items.append(["no": String(data.lotteryNo), "item": String(data.result)])
        }
        
        //追加する配列の開始回数
        let countFrom = items.count + 1
        
        //抽選回数
        let lotteryCount = TextLotterySettingData.first!.lotteryCount
        
        //残りの抽選回数が存在する場合
        if countFrom < lotteryCount {
            //残りの抽選回数分items配列を追加
            for i in countFrom ... lotteryCount {
                items.append(["no": String(i), "item": "?"])
            }
        }
        return items
    }
    
    //********************************************
    //抽選処理
    //********************************************
    func lottery() {
        //抽選アイテム配列を一時配列へ入れる
        itemsTemp = items
        
        //抽選処理
        let result = lotteryProcess()
        
        if result != "" {
            let lotteryNo = resultCount
            //抽選結果登録
            let DataModel = TextLotteryResultDataModel.init(id: id, lotteryNo: lotteryNo, result: result)
            modelContext.insert(DataModel)
            
            //抽選アニメーション制御フラグ
            isLotteryAnimating = true
            
            Task{
                //3秒後に以下の処理を実行
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                
                //抽選アニメーションを終了
                isLotteryAnimating = false
                
                //抽選結果を表示
                isLotteryResult = true
                //1秒後に以下の処理を実施
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                //抽選結果表示を終了
                isLotteryResult = false
                
                //画面表示用抽選結果一覧配列を再取得
                items = itemsTemp
            }
        }
    }
    
    //********************************************
    //一括抽選処理
    //********************************************
    func bulkLottery(){
        //抽選アイテム配列を一時配列へ入れる
        itemsTemp = items
        
        //残りの抽選回数分ループで抽選処理
        var bool = false
        for _ in  resultCount ... lotteryCount{
            //抽選処理
            let result = lotteryProcess()
            
            if result != "" {
                let lotteryNo = resultCount
                
                //抽選結果登録
                let DataModel = TextLotteryResultDataModel.init(id: id, lotteryNo: lotteryNo, result: result)
                modelContext.insert(DataModel)
                bool = true
            }
        }
        
        if bool == true {
            //抽選アニメーション制御フラグ
            isLotteryAnimating = true
            
            Task{
                //3秒後に以下の処理を実行
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                
                //抽選アニメーションを終了
                isLotteryAnimating = false
                
                //画面表示用抽選結果一覧配列を再取得
                items = itemsTemp
            }
        }
    }
    
    //********************************************
    //抽選処理
    //********************************************
    public func lotteryProcess() -> String {
        //重複抽選フラグ
        let duplicateFlag = TextLotterySettingData.first!.duplicateFlag
        //残り抽選回数を確認
        let zanCount = lotteryCount - resultCount
        //抽選結果
        var result: String = ""
        
        var indexNo: Int = 0
        let fromNo: Int  = 1
        let toNo: Int    = TextLotterySettingTextData.count

        if zanCount > 0 {
            var isCheck: Bool = false
            while isCheck == false {
                isCheck = true
                //ランダムで抽選結果文字を取得
                indexNo = Int.random(in: fromNo ... toNo) - 1
                result = TextLotterySettingTextData[indexNo].lotteryText
                print(TextLotterySettingTextData[indexNo].lotteryText)
                
                //重複不可の場合で、結果が重複の場合はもう１度ランダムで抽選する
                if duplicateFlag == false {
                    itemsTemp.forEach { val in
                        if val["item"] == result {
                            isCheck = false
                        }
                    }
                }
                
                //除外文字に該当の場合はもう１度ランダムで抽選する
                TextLotterySettingNotTextData.enumerated().forEach {key, val in
                    if result == val.notText {
                        isCheck = false
                    }
                }
            }
            //現在の抽選回数の更新
            resultCount = resultCount + 1
            
            //画面表示用抽選結果一覧配列へ今回の結果を上書き
            itemsTemp.forEach { val in
                if Int(val["no"]!) == resultCount {
                    itemsTemp[Int(val["no"]!)! - 1]["item"] = String(result)
                }
            }
        }
        rotteryResultModel.result = result
        return result
    }
    
    //********************************************
    //リセット処理
    //********************************************
    func reset() {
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
        
         //数字抽選結果データ・画面表示用抽選結果一覧配列・現在の抽選回数 をクリア
         items = []
         resultCount = 0
        
        //IDを条件に数字抽選結果データを取得(抽選番号昇順)
        let targetResultData = FetchDescriptor<TextLotteryResultDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            TextLotteryResultData = try modelContext.fetch(targetResultData)
        } catch {
            print("文字抽選結果データ取得エラー")
        }
        
        //画面表示用抽選結果一覧配列を再取得
        items = getItems()
    }
}
