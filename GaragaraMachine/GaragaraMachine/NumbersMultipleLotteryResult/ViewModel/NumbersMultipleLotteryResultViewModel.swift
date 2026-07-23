//  複数賞品抽選式（数字）結果（拡張）
//  NumbersMultipleLotteryResultView.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData
import SwiftUI

@Observable
final class NumbersMultipleLotteryResultViewModel{
    //id
    var id: String = ""
    //選択された賞品番号
    var prizeNo: Int = 0
    //選択された賞品タイトル
    var prizeTitle: String = ""
    //抽選回数
    var prizeLotteryCount: Int = 0
    //現在の抽選回数
    var resultCount: Int = 0
    //抽選アイテム
    var items: [[String:String]] = []
    var itemsTemp: [[String:String]] = []
    //抽選アイテムのカラム設定
    let columns = Array(repeating: GridItem(.flexible(), spacing: 5), count: 4)
    
    //数字抽選（複数賞品）設定データ取得
    var settingData: [NumbersMultipleLotterySettingDataModel] = []
    //数字抽選（複数賞品）賞品リストデータ取得
    var prizeListSettingData: [NumbersMultiplePrizeListSettingDataModel] = []
    //数字抽選（複数賞品）結果データ取得
    var NumbersMultipleResultData: [NumbersMultipleResultDataModel] = []
    //数字抽選（複数賞品）同一IDの全ての結果データ取得
    var AllNumbersMultipleResultData: [NumbersMultipleResultDataModel] = []
    
    //数字抽選（複数賞品）設定画面制御フラグ
    var isSettingView: Bool = false
    //抽選アニメーション制御フラグ
    var isLotteryAnimating: Bool = false
    //抽選結果表示制御フラグ
    var isLotteryResult: Bool = false
    //リセットアラート制御フラグ
    var isResetAlert: Bool = false
    
    //モデルコンテキスト
    let modelContext: ModelContext
    
    //イニシャライズ
    init(id: String, prizeNo: Int, modelContext: ModelContext){
        self.id = id
        self.prizeNo = prizeNo
        self.modelContext = modelContext
        //DBデータ取得
        RetrieveData()
    }

    //********************************************
    //DBデータ取得
    //********************************************
    func RetrieveData(){
        //IDを条件に数字抽選（複数賞品）設定データを取得
        let targetSettingData = FetchDescriptor<NumbersMultipleLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            settingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("数字抽選（複数賞品）設定データ取得エラー")
        }
        
        //IDを条件に数字抽選（複数賞品）賞品リストデータを取得
        let targetPrizeListSettingData = FetchDescriptor<NumbersMultiplePrizeListSettingDataModel>(
            predicate: #Predicate {$0.id == id && $0.prizeNo == prizeNo}
        )
        
        do {
            prizeListSettingData = try modelContext.fetch(targetPrizeListSettingData)
        } catch {
            print("数字抽選（複数賞品）賞品リスト設定データ取得エラー")
        }

        //IDを条件に数字抽選（複数賞品）結果データを取得(抽選番号昇順)
        let targetRsultData = FetchDescriptor<NumbersMultipleResultDataModel>(
            predicate: #Predicate {$0.id == id && $0.prizeNo == prizeNo},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            NumbersMultipleResultData = try modelContext.fetch(targetRsultData)
        } catch {
            print("数字抽選（複数賞品）結果データ取得エラー")
        }
        
        //IDを条件に数字抽選（複数賞品）同一ID全ての結果データを取得(抽選番号昇順)
        let targetAllRsultData = FetchDescriptor<NumbersMultipleResultDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            AllNumbersMultipleResultData = try modelContext.fetch(targetAllRsultData)
        } catch {
            print("数字抽選（複数賞品）同一ID全ての結果データ取得エラー")
        }
    }

    //********************************************
    //数字抽選結果データ取得　抽選アイテム一覧配列を取得
    //********************************************
    func getLotteryResultData() {
        //賞品タイトル
        prizeTitle = prizeListSettingData.first!.prizeTitle
        //抽選回数
        prizeLotteryCount = prizeListSettingData.first!.prizeLotteryCount
        //現在の抽選回数
        resultCount = NumbersMultipleResultData.count
        //画面表示用抽選結果一覧配列を取得
        getItems()
    }

    //********************************************
    //画面表示用抽選結果一覧配列を取得
    //********************************************
    public func getItems(){
        //抽選結果データから画面表示用抽選結果一覧配列を作成
        NumbersMultipleResultData.forEach { (data) in
            items.append(["no": String(data.lotteryNo), "item": String(data.result)])
        }
        
        //追加する配列の開始回数
        let countFrom = items.count + 1
        
        //残りの抽選回数が存在する場合
        if countFrom <= prizeLotteryCount {
            //残りの抽選回数分items配列を追加
            for i in countFrom ... prizeLotteryCount {
                items.append(["no": String(i), "item": "?"])
            }
        }
    }
    
    //********************************************
    //抽選処理
    //********************************************
    func lottery() {
        //抽選アイテム配列を一時配列へ入れる
        itemsTemp = items
        
        //抽選処理
        let result = lotteryProcess()
        
        if result != 0 {
            let lotteryNo = resultCount
            //抽選結果登録
            let DataModel = NumbersMultipleResultDataModel.init(id: id, prizeNo: prizeNo, lotteryNo: lotteryNo, result: String(result))
            modelContext.insert(DataModel)
            try? modelContext.save()
            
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
        for _ in  resultCount ... prizeLotteryCount{
            //抽選処理
            let result = lotteryProcess()
            
            if result != 0 {
                let lotteryNo = resultCount
                
                //抽選結果登録
                let DataModel = NumbersMultipleResultDataModel.init(id: id, prizeNo: prizeNo, lotteryNo: lotteryNo, result: String(result))
                modelContext.insert(DataModel)
                try? modelContext.save()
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
        let numFrom = settingData.first!.numFrom
        //抽選数字TO
        let numTo = settingData.first!.numTo
        //重複抽選フラグ
        let duplicateFlag = settingData.first!.duplicateFlag
        //出現しない数字(配列)
        let notNumberCsv = settingData.first!.notNumberCsv!
        let notNumberList = notNumberCsv.split(separator: ",").compactMap { Int($0) }
        
        //残り抽選回数を確認
        let zanCount = prizeLotteryCount - resultCount
        
        //抽選結果数字を取得
        print(itemsTemp)
        var result: Int = 0
        if zanCount > 0 {
            var isCheck: Bool = false
            while isCheck == false {
                isCheck = true
                //ランダムで抽選結果数字を取得
                result = Int.random(in: numFrom ... numTo)
                
                //重複不可の場合で、結果が重複の場合はもう１度ランダムで抽選する
                if duplicateFlag == false {
                    //対象賞品リストの抽選結果と比較
                    itemsTemp.forEach { val in
                        if Int(val["item"]!) == result {
                            isCheck = false
                        }
                    }
                    
                    //同一ID全ての抽選結果と比較
                    AllNumbersMultipleResultData.forEach { val in
                        if Int(val.result) == result {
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
        //対象IDかつ賞品番号の抽選結果を取得
        let descriptor = FetchDescriptor<NumbersMultipleResultDataModel>(
            predicate: #Predicate {$0.id == id && $0.prizeNo == prizeNo}
        )
        
        //抽選結果をループ処理にて削除
        if let results = try? modelContext.fetch(descriptor) {
            results.forEach{val in
                modelContext.delete(val)
            }
            try? modelContext.save()
        }
        
        //画面表示用抽選結果一覧配列・現在の抽選回数 をクリア
        items = []
        resultCount = 0
        
        //IDを条件に複数賞品抽選式（数字）結果データを取得(抽選番号昇順)
        let targetRsultData = FetchDescriptor<NumbersMultipleResultDataModel>(
            predicate: #Predicate {$0.id == id && $0.prizeNo == prizeNo},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            NumbersMultipleResultData = try modelContext.fetch(targetRsultData)
        } catch {
            print("複数賞品抽選式（数字）結果データ取得エラー")
        }
        
        //IDを条件に数字抽選（複数賞品）同一ID全ての結果データを取得(抽選番号昇順)
        let targetAllRsultData = FetchDescriptor<NumbersMultipleResultDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.lotteryNo, order: .forward)]
        )
        
        do {
            AllNumbersMultipleResultData = try modelContext.fetch(targetAllRsultData)
        } catch {
            print("数字抽選（複数賞品）同一ID全ての結果データ取得エラー")
        }
        
        //画面表示用抽選結果一覧配列を再取得
        getItems()
    }
}
