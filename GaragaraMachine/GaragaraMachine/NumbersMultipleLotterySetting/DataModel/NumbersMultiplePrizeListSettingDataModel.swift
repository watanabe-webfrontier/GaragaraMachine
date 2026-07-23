//　複数賞品抽選式（数字）賞品リストデータモデル
//  NumbersMultiplePrizeListSettingDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class NumbersMultiplePrizeListSettingDataModel {
    //ID
    var id: String
    //賞品番号
    var prizeNo: Int
    //賞品タイトル
    var prizeTitle: String
    //賞品の抽選回数
    var prizeLotteryCount: Int
    
    init(id: String, prizeNo: Int, prizeTitle: String, prizeLotteryCount: Int) {
        self.id = id
        self.prizeNo = prizeNo
        self.prizeTitle = prizeTitle
        self.prizeLotteryCount = prizeLotteryCount
    }
}
