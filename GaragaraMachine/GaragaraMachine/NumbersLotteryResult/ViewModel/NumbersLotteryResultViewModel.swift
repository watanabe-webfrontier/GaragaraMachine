//  数字抽選結果画面ビューモデル
//  NumbersLotteryResultViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData
import SwiftUI

@Observable
final class NumbersLotteryResultViewModel{
    //id
    var id: String = ""
    //タイトル
    var title: String = ""
    //抽選回数
    var lotteryCount: Int = 0
    //現在の抽選回数
    var resultCount: Int = 0
    //抽選アイテム
    var items: [[String:String]] = []
    var itemsTemp: [[String:String]] = []
    //抽選アイテムのカラム設定
    let columns = Array(repeating: GridItem(.flexible(), spacing: 5), count: 4)
    
    //数字抽選設定データ取得変数
    var NumbersLotterySettingData: [NumbersLotterySettingDataModel] = []
    //数字抽選結果データ取得
    var NumbersLotteryResultData: [NumbersLotteryResultDataModel] = []
    
    //数字抽選設定画面制御フラグ
    var isNumbersLotterySettingView: Bool = false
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
        //IDを条件に数字抽選設定データを取得
        let targetSettingData = FetchDescriptor<NumbersLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            NumbersLotterySettingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("数字抽選設定データ取得エラー")
        }
        
        //IDを条件に数字抽選結果データを取得(抽選番号昇順)
        let targetRsultData = FetchDescriptor<NumbersLotteryResultDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            NumbersLotteryResultData = try modelContext.fetch(targetRsultData)
        } catch {
            print("数字抽選結果データ取得エラー")
        }
    }
    
    //********************************************
    //数字抽選結果データ取得　抽選アイテム一覧配列を取得
    //********************************************
    func getLotteryResultData() {
        
        title = NumbersLotterySettingData.first!.title
        //抽選回数
        lotteryCount = NumbersLotterySettingData.first!.lotteryCount
        //現在の抽選回数
        resultCount = NumbersLotteryResultData.count
        //画面表示用抽選結果一覧配列を取得
        getItems()
    }
    
    //********************************************
    //画面表示用抽選結果一覧配列を取得
    //********************************************
    func getItems() {
        //数字抽選結果データから画面表示用抽選結果一覧配列を作成
        NumbersLotteryResultData.forEach { (data) in
            items.append(["no": String(data.lotteryNo), "item": String(data.result)])
        }
        
        //追加する配列の開始回数
        let countFrom = items.count + 1
        
        //抽選回数
        let lotteryCount = NumbersLotterySettingData.first!.lotteryCount
        
        //残りの抽選回数が存在する場合
        if countFrom <= lotteryCount {
            //残りの抽選回数分items配列を追加
            for i in countFrom ... lotteryCount {
                items.append(["no": String(i), "item": "?"])
            }
        }
    }
    
    //********************************************
    //単独抽選処理
    //********************************************
    func lottery() {
        //抽選アイテム配列を一時配列へ入れる
        itemsTemp = items
        
        //抽選処理
        let result = lotteryProcess()
        
        if result != 0 {
            let lotteryNo = resultCount
            //抽選結果登録
            let DataModel = NumbersLotteryResultDataModel.init(id: id, lotteryNo: lotteryNo, result: String(result))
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
            
            if result != 0 {
                let lotteryNo = resultCount
                
                //抽選結果登録
                let DataModel = NumbersLotteryResultDataModel.init(id: id, lotteryNo: lotteryNo, result: String(result))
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
    public func lotteryProcess() -> Int {
        //抽選数字FROM
        let numFrom = NumbersLotterySettingData.first!.numFrom
        //抽選数字TO
        let numTo = NumbersLotterySettingData.first!.numTo
        //重複抽選フラグ
        let duplicateFlag = NumbersLotterySettingData.first!.duplicateFlag
        //出現しない数字(配列)
        let notNumberCsv = NumbersLotterySettingData.first!.notNumberCsv!
        let notNumberList = notNumberCsv.split(separator: ",").compactMap { Int($0) }
        
        //残り抽選回数を確認
        let zanCount = lotteryCount - resultCount
        
        //抽選結果数字を取得
        var result: Int = 0
        if zanCount > 0 {
            var isCheck: Bool = false
            while isCheck == false {
                isCheck = true
                //ランダムで抽選結果数字を取得
                result = Int.random(in: numFrom ... numTo)
                
                //重複不可の場合で、結果が重複の場合はもう１度ランダムで抽選する
                if duplicateFlag == false {
                    itemsTemp.forEach { val in
                        if Int(val["item"]!) == result {
                            isCheck = false
                        }
                    }
                }
                
                //出現しない数字に該当の場合はもう１度ランダムで抽選する
                notNumberList.forEach { notNumber in
                    if result == notNumber {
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
        
        rotteryResultModel.result = String(result)
        return result
    }
    
    //********************************************
    //リセット処理
    //********************************************
    func reset() {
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
        
        //画面表示用抽選結果一覧配列・現在の抽選回数 をクリア
        items = []
        resultCount = 0
        
        //IDを条件に数字抽選結果データを取得(抽選番号昇順)
        let targetRsultData = FetchDescriptor<NumbersLotteryResultDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            NumbersLotteryResultData = try modelContext.fetch(targetRsultData)
        } catch {
            print("数字抽選結果データ取得エラー")
        }
        
        //画面表示用抽選結果一覧配列を再取得
        getItems()
    }
}
