//  複数賞品抽選式（文字）結果データモデル
//  TextMultipleLotteryResultDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class TextMultipleLotteryResultDataModel {
    //ID
    var id: String
    //賞品番号
    var prizeNo: Int
    //抽選番号
    var lotteryNo: Int
    //抽選結果
    var result: String
    
    init(id: String, prizeNo: Int, lotteryNo: Int, result: String) {
        self.id = id
        self.prizeNo = prizeNo
        self.lotteryNo = lotteryNo
        self.result = result
    }
}
