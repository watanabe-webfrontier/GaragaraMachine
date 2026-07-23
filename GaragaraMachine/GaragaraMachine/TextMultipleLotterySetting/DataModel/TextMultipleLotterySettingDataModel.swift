//　複数賞品抽選式（文字）データモデル
//  TextMultipleLotterySettingDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class TextMultipleLotterySettingDataModel {
    //ID
    var id: String
    //抽選タイトル
    var title: String
    //重複抽選フラグ
    var duplicateFlag: Bool
    
    init(id: String, title: String, duplicateFlag: Bool) {
        self.id = id
        self.title = title
        self.duplicateFlag = duplicateFlag
    }
}
