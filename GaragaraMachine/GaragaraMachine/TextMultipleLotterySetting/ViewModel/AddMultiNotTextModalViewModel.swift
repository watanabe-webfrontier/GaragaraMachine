//  文字抽選（複数賞品）除外文字追加ビューモデル
//  AddMultiNotTextModalViewModel.swift
//  GaragaraMachine
//
//

import Foundation

@Observable
final class AddMultiNotTextModalViewModel{
    //抽選文字配列
    var lotteryTextArray: [String] = []
    //除外文字配列
    var notTextArray: [String] = []
    //選択アイテム
    var selectItem: String = ""
    //除外文字削除アラート
    var isDeleteNotTextAlert: Bool = false
    //除外文字のインデックス
    var selectIndex: Int? = nil
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""

    //*******************************//
    //除外文字追加バリデーション
    //*******************************//
    public func notTextValidate(notText: String){
        errCheck = false
        errMessage = ""
        
        //重複チェック
        if notTextArray.contains(notText) {
            errCheck = true
            errMessage += "同じ除外文字は重複して追加できません\n"
        }
        
        //抽選文字の全てを除外文字に設定はできない
        if (lotteryTextArray.count - notTextArray.count) == 1 {
            errCheck = true
            errMessage += "抽選文字の全てを除外文字に設定することはできません\n"
        }
    }
}
