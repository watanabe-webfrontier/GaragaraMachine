//  数字抽選設定データモデル
//  NumbersLotterySettingDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class NumbersLotterySettingDataModel {
    //ID
    var id: String
    //抽選タイトル
    var title: String
    //抽選数字FROM
    var numFrom: Int
    //抽選数字TO
    var numTo: Int
    //抽選回数
    var lotteryCount: Int
    //重複抽選フラグ
    var duplicateFlag: Bool
    //出現しない数字(カンマ区切り)
    var notNumberCsv: String?
    
    init(id: String, title: String, numFrom: Int, numTo: Int, lotteryCount: Int, duplicateFlag: Bool, notNumberCsv: String) {
        self.id = id
        self.title = title
        self.numFrom = numFrom
        self.numTo = numTo
        self.lotteryCount = lotteryCount
        self.duplicateFlag = duplicateFlag
        self.notNumberCsv = notNumberCsv
    }
}
