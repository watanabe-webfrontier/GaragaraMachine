//  文字抽選（複数賞品）抽選文字追加ビューモデル
//  AddMultiLotteryTextModalViewModel.swift
//  GaragaraMachine
//
//

import Foundation
import SwiftUI

@Observable
final class AddMultiLotteryTextModalViewModel {
    //抽選文字配列
    var lotteryTextArray: [String] = []
    //抽選文字
    var lotteryText: String = ""
    //抽選文字削除アラート
    var isDeleteLotteryTextAlert: Bool = false
    //抽選文字のインデックス
    var selectIndex: Int? = nil
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""

    //*******************************//
    //抽選文字追加バリデーション
    //*******************************//
    public func lotteryTextValidate(){
        //初期化
        errCheck = false
        errMessage = ""
        
        //200個まで
        if lotteryTextArray.count >= 200 {
            errCheck = true
            errMessage += "抽選文字の登録は200個までです\n"
        }
        
        //重複チェック
        if lotteryTextArray.contains(lotteryText) {
            errCheck = true
            errMessage += "同じ抽選文字は重複して追加できません\n"
        }
    }
}
