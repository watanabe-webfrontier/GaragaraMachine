//  文字抽選設定データモデル
//  TextLotterySettingDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class TextLotterySettingDataModel {
    //ID
    var id: String
    //抽選タイトル
    var title: String
    //抽選回数
    var lotteryCount: Int
    //重複抽選フラグ
    var duplicateFlag: Bool
    
    init(id: String, title: String, lotteryCount: Int, duplicateFlag: Bool) {
        self.id = id
        self.title = title
        self.lotteryCount = lotteryCount
        self.duplicateFlag = duplicateFlag
    }
}




