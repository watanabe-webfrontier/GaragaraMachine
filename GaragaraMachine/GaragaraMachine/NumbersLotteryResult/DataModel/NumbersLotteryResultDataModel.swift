//  数字抽選結果データモデル
//  NumbersLotteryResultDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class NumbersLotteryResultDataModel {
    //ID
    var id: String
    //抽選番号
    var lotteryNo: Int
    //抽選結果
    var result: String
    
    init(id: String, lotteryNo: Int, result: String) {
        self.id = id
        self.lotteryNo = lotteryNo
        self.result = result
    }
}
