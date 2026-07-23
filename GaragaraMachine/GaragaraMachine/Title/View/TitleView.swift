//  タイトル画面
//  TitleView.swift
//  GaragaraMachine
//
//

import SwiftUI
import SwiftData

struct TitleView: View {
    @State var isContentListView = false
    @State var isIDFAView = false
    
    //ViewModel
    @State var viewModel = TitleViewModel()
    
    var body: some View {
        VStack {
            Spacer()
            Image("testlogo2")
                .resizable()
                .frame(width: 360, height: 360)
                .offset(x: 0, y: -20)
            Spacer()
            Button(){
                //ATTダイアログ表示
                viewModel.ATTrackingCheck()
                isContentListView.toggle()
            } label: {
                Text("START")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .font(.title.bold())
                    .background(.originalRed)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            //抽選コンテンツリスト画面へ遷移
            .fullScreenCover(isPresented: $isContentListView) {
                //SwiftData
                let ModelContainer = GaragaraMachineApp()
                ContentListView()
                    .modelContainer(ModelContainer.sharedModelContainer)
            }
            
            //IDFA確認
//            Button(){
//                isIDFAView.toggle()
//            } label: {
//                Text("IDFA")
//                    .frame(maxWidth: .infinity)
//                    .padding()
//                    .font(.title.bold())
//                    .background(.originalRed)
//                    .foregroundStyle(.white)
//                    .clipShape(RoundedRectangle(cornerRadius: 10))
//            }
//            //抽選コンテンツリスト画面へ遷移
//            .fullScreenCover(isPresented: $isIDFAView) {
//                IDFAView()
//            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    TitleView()
}
