//
//  ContentListDataModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftData

@Model
final class ContentListDataModel {
    //ID
    var id: String
    //抽選タイプ
    var type: String
    //抽選タイトル
    var title: String
    
    
    init(id: String, type: String, title: String) {
        self.id = id
        self.type = type
        self.title = title
    }
}
