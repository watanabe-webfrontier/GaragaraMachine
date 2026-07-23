//　除外数字追加モーダルビューモデル
//  AddNumbersMultipleNotNumberModalViewModel.swift
//  GaragaraMachine
//
//

import Foundation

@Observable
final class AddNumbersMultipleNotNumberModalViewModel{
    //抽選数字FROM
    var numFrom: Int? = nil
    //抽選数字TO
    var numTo: Int? = nil
    //出現しない数字
    var inputNotNumber: Int? = nil
    //出現しない数字配列
    var notNumberArray: [Int] = []
    //選択アイテム
    var selectItem: String = ""
    //除外数字削除アラート
    var isDeleteNotNumberAlert: Bool = false
    //除外数字のインデックス
    var selectIndex: Int? = nil
    //バリデーションエラー
    var errCheck: Bool = false
    var errMessage: String = ""

    //*******************************//
    //出現しない数字設定バリデーションチェック
    //*******************************//
    public func notInputNumberValidate(){
        //初期化
        errCheck = false
        errMessage = ""
        
        //出現しない数字が、抽選数字FROM～TOの範囲内か判定
        if numFrom! > inputNotNumber! || inputNotNumber! > numTo! {
            errCheck = true
            errMessage += "抽選数字(最小)～(最大)の範囲内で設定してください。\n"
        }
        
        //出現しない数字重複登録確認
        notNumberArray.forEach{val in
            if inputNotNumber == val {
                errCheck = true
                errMessage += "既に登録されている番号です。\n"
            }
        }

        //抽選数字TOから、出現しない数字を除いて残りが１個の場合はエラー
        if (numTo! - notNumberArray.count) == 1 {
            errCheck = true
            errMessage += "全ての抽選数字を出現しない設定にすることはできません。\n"
        }

        //出現しない数字の最大数50個まで
        if notNumberArray.count == 50 {
            errCheck = true
            errMessage += "出現しない数字の設定は50個を超えて設定することはできません。\n"
        }
    }
}
