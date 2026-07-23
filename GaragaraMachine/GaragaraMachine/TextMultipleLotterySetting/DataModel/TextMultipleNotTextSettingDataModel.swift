//  複数賞品抽選式（文字）除外文字データモデル
//  TextMultipleNotTextSettingDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class TextMultipleNotTextSettingDataModel {
    //ID
    var id: String
    //No,
    var no: Int
    //除外文字
    var notText: String
    
    init(id: String, no: Int, notText: String) {
        self.id = id
        self.no = no
        self.notText = notText
    }
}
