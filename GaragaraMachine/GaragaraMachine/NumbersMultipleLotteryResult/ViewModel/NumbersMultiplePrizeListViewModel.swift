//  数字抽選（複数賞品）賞品リスト画面ビューモデル
//  NumbersMultiplePrizeListViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Observable
final class NumbersMultiplePrizeListViewModel{
    //id
    var id: String = ""
    //賞品リスト配列
    var prizeListArray: [[String:String]] = []
    //選択したリストの賞品番号
    var selectedPrizeList: SelectedPrizeList?
    //複数賞品抽選式（数字）設定データ取得
    var settingData: [NumbersMultipleLotterySettingDataModel] = []
    //複数賞品抽選式（数字）賞品リストデータ取得
    var prizeListSettingData: [NumbersMultiplePrizeListSettingDataModel] = []
    //複数賞品抽選式（数字）設定画面制御フラグ
    var isSettingView: Bool = false
    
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
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.prizeNo, order: .forward)]
        )
        
        do {
            prizeListSettingData = try modelContext.fetch(targetPrizeListSettingData)
        } catch {
            print("数字抽選（複数賞品）賞品リストデータ取得エラー")
        }
    }

    //********************************************
    //複数賞品抽選式（数字）賞品リストデータ取得
    //********************************************
    func getPrizeList() {
        prizeListSettingData.forEach { (data) in
            prizeListArray.append(["prizeNo": String(data.prizeNo), "prizeTitle": String(data.prizeTitle)])
        }
    }
}
