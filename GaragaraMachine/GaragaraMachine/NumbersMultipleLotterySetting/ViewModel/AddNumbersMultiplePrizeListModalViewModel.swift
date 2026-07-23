//　賞品リスト追加モーダルビューモデル
//  AddNumbersMultiplePrizeListModalViewModel.swift
//  GaragaraMachine
//
//

import Foundation

@Observable
final class AddNumbersMultiplePrizeListModalViewModel{
    //抽選数字FROM
    var numFrom: Int = 0
    //抽選数字TO
    var numTo: Int = 0
    //重複抽選フラグ
    var duplicateFlag: Bool = false
    //賞品リスト配列
    var prizeListArray: [[String:String]] = []
    //出現しない数字配列
    var notNumberArray: [Int] = []
    //賞品名
    var prizeTitle: String = ""
    //抽選回数
    var prizeLotteryCount: Int? = nil
    //賞品名（編集）
    var editPrizeTitle: String = ""
    //抽選回数（編集）
    var editPrizeLotteryCount: Int? = 0
    //選択した編集対象のkey
    var editSelectKey: Int = 0
    //賞品リスト削除アラート
    var isDeletePrizeListAlert: Bool = false
    //賞品リストのインデックス
    var selectIndex: Int? = nil
    //賞品リスト編集
    var isShowEditPrizeList: Bool = false
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""


    //********************************************
    //賞品リスト追加バリデーション
    //********************************************
    func prizeListvalidate() {
        //初期化
        errCheck = false
        errMessage = ""

        //賞品名有無チェック
        if prizeTitle == "" {
            errCheck = true
            errMessage += "賞品名を入力してください。\n"
        }

        //賞品重複チェック
        prizeListArray.enumerated().forEach {key, val in
            if prizeListArray[key]["prizeTitle"] == prizeTitle {
                errCheck = true
                errMessage += "同じ賞品名は重複して追加できません。\n"
            }
        }

        //抽選回数チェック（未入力または0回はエラー）
        prizeLotteryCount = prizeLotteryCount ?? 0
        if prizeLotteryCount == 0 || prizeLotteryCount == nil {
            errCheck = true
            errMessage += "抽選回数を入力してください。\n"
        }

        //抽選回数チェック（重複なしの場合）
        if duplicateFlag == false {
            //抽選数字(抽選対象)個数
            let maxCount = numTo - (numFrom - 1) - notNumberArray.count
            
            //現在の賞品リストの抽選回数の合計を算出
            var totalCount: Int = 0
            prizeListArray.enumerated().forEach {key, val in
                totalCount += Int(val["prizeLotteryCount"]!) ?? 0
            }
            
            //判定
            if maxCount < (totalCount + prizeLotteryCount!) {
                errCheck = true
                errMessage += "抽選回数は抽選数字(抽選対象)範囲内（合計で\(maxCount)回以内）で設定してください。\n"
            }
        }
        
        //抽選回数チェック（重複ありの場合）
        if duplicateFlag == true {
            if prizeLotteryCount! > 100 && errCheck == false {
                errCheck = true
                errMessage += "抽選回数は100回以内で設定してください。\n"
            }
        }
        
        //賞品リスト最大数チェック（30個超はエラー）
        if prizeListArray.count == 30 {
            errCheck = true
            errMessage += "賞品リストは30個以内で設定してください。\n"
        }
    }
    
    //********************************************
    //賞品リスト編集バリデーション
    //********************************************
    func editPrizeListValidate() {
        //初期化
        errCheck = false
        errMessage = ""
        
        //賞品名有無チェック
        if editPrizeTitle == "" {
            errCheck = true
            errMessage += "賞品名を入力してください。\n"
        }
        
        //賞品重複チェック
        prizeListArray.enumerated().forEach {key, val in
            //編集対象と同一分はスキップ
            if editSelectKey == key {
                return
            }
            
            if prizeListArray[key]["prizeTitle"] == editPrizeTitle {
                errCheck = true
                errMessage += "同じ賞品名は重複して追加できません。\n"
            }
        }
        
        //抽選回数チェック（未入力または0回はエラー）
        editPrizeLotteryCount = editPrizeLotteryCount ?? 0
        if editPrizeLotteryCount == 0 || editPrizeLotteryCount == nil {
            errCheck = true
            errMessage += "抽選回数を入力してください。\n"
        }
        
        //抽選回数チェック（重複なしの場合）
        if duplicateFlag == false {
            //抽選数字(抽選対象)個数
            let maxCount = numTo - (numFrom - 1) - notNumberArray.count
            
            //現在の賞品リストの抽選回数の合計を算出
            var totalCount: Int = 0
            prizeListArray.enumerated().forEach {key, val in
                //編集対象と同一分はスキップ
                if editSelectKey == key {
                    return
                }
                totalCount += Int(val["prizeLotteryCount"]!) ?? 0
            }
            
            //判定
            if maxCount < (totalCount + editPrizeLotteryCount!) {
                errCheck = true
                errMessage += "抽選回数は抽選数字(抽選対象)範囲内（合計で\(maxCount)回以内）で設定してください。\n"
            }
        }
        
        //抽選回数チェック（重複ありの場合）
        if duplicateFlag == true {
            if editPrizeLotteryCount! > 100 && errCheck == false {
                errCheck = true
                errMessage += "抽選回数は100回以内で設定してください。\n"
            }
        }
    }
    
    //********************************************
    //賞品リスト配列内容の変更処理
    //********************************************
    func editPrizeListArray(){
        prizeListArray[editSelectKey]["prizeTitle"]        = editPrizeTitle
        prizeListArray[editSelectKey]["prizeLotteryCount"] = String(editPrizeLotteryCount!)
    }
}
