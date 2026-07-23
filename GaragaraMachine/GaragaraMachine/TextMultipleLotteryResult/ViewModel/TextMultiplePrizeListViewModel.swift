//  文字抽選（複数賞品）賞品リストビューモデル
//  TextMultiplePrizeListViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@MainActor
@Observable
final class TextMultiplePrizeListViewModel{
    //id
    var id: String = ""
    //賞品リスト配列
    var prizeListArray: [[String:String]] = []
    //選択したリストの賞品番号
    var selectedTextMultiPrizeList: SelectedTextMultiPrizeList?
    //複数賞品抽選式（数字）設定画面制御フラグ
    var isSettingView: Bool = false

    //複数賞品抽選式（文字）設定データ取得
    var settingData: [TextMultipleLotterySettingDataModel] = []
    //複数賞品抽選式（文字）賞品リストデータ取得
    var prizeListSettingData: [TextMultiplePrizeListSettingDataModel] = []
    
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
        //IDを条件に複数賞品抽選式（文字）設定データを取得
        let targetSettingData = FetchDescriptor<TextMultipleLotterySettingDataModel>(
            predicate: #Predicate {$0.id == id}
        )
        
        do {
            settingData = try modelContext.fetch(targetSettingData)
        } catch {
            print("複数賞品抽選式（文字）設定データ取得エラー")
        }
        
        //IDを条件に複数賞品抽選式（数字）賞品リストデータを取得
        let targetPrizeListSettingData = FetchDescriptor<TextMultiplePrizeListSettingDataModel>(
            predicate: #Predicate {$0.id == id},
            sortBy: [SortDescriptor(\.prizeNo, order: .forward)]
        )
        
        do {
            prizeListSettingData = try modelContext.fetch(targetPrizeListSettingData)
        } catch {
            print("複数賞品抽選式（文字）賞品リストデータ取得エラー")
        }
    }
    
    //********************************************
    //画面表示用賞品リスト配列を取得
    //********************************************
    func getPrizeList() {
        //賞品リスト設定データから画面表示用配列を作成
        prizeListSettingData.forEach { (data) in
            prizeListArray.append(["prizeNo": String(data.prizeNo), "prizeTitle": String(data.prizeTitle)])
        }
    }
}
