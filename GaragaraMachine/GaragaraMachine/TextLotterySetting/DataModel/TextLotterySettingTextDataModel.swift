//  文字抽選抽選文字データモデル
//  TextLotterySettingTextDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class TextLotterySettingTextDataModel {
    //ID
    var id: String
    //No,
    var no: Int
    //抽選文字
    var lotteryText: String
    
    init(id: String, no: Int, lotteryText: String) {
        self.id = id
        self.no = no
        self.lotteryText = lotteryText
    }
}
