//
//  GaragaraMachineApp.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData
import GoogleMobileAds

@main
struct GaragaraMachineApp: App {
    
    init() {
        //AdMob
        MobileAds.shared.start(completionHandler: nil)
    }
    
    //SwiftData
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            //コンテンツリスト
            ContentListDataModel.self,
            //数字抽選式
            NumbersLotterySettingDataModel.self,
            NumbersLotteryResultDataModel.self,
            //文字抽選式
            TextLotterySettingDataModel.self,
            TextLotterySettingTextDataModel.self,
            TextLotterySettingNotTextDataModel.self,
            TextLotteryResultDataModel.self,
            //複数賞品抽選式（数字）
            NumbersMultipleLotterySettingDataModel.self,
            NumbersMultiplePrizeListSettingDataModel.self,
            NumbersMultipleResultDataModel.self,
            //複数賞品抽選式（文字）
            TextMultipleLotterySettingDataModel.self,
            TextMultiplePrizeListSettingDataModel.self,
            TextMultipleLotteryTextSettingDataModel.self,
            TextMultipleNotTextSettingDataModel.self,
            TextMultipleLotteryResultDataModel.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    var body: some Scene {
        WindowGroup {
            TitleView()
        }
    }
}
