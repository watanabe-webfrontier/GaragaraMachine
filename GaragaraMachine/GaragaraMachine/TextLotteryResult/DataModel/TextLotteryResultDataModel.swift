//  文字抽選結果データモデル
//  TextLotteryResultDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class TextLotteryResultDataModel {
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
