//　複数賞品抽選式（数字）設定データモデル
//  NumbersMultipleLotterySettingDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class NumbersMultipleLotterySettingDataModel {
    //ID
    var id: String
    //抽選タイトル
    var title: String
    //抽選数字FROM
    var numFrom: Int
    //抽選数字TO
    var numTo: Int
    //重複抽選フラグ
    var duplicateFlag: Bool
    //出現しない数字(カンマ区切り)
    var notNumberCsv: String?
    
    init(id: String, title: String, numFrom: Int, numTo: Int, duplicateFlag: Bool, notNumberCsv: String) {
        self.id = id
        self.title = title
        self.numFrom = numFrom
        self.numTo = numTo
        self.duplicateFlag = duplicateFlag
        self.notNumberCsv = notNumberCsv
    }
}
