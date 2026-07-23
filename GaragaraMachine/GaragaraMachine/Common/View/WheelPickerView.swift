//
//  WheelPickerView.swift
//  GaragaraMachine
//
//

import SwiftUI

struct WheelPickerView: View {
    @State private var isPickerShowing = false
    @State private var temporary = 0
    @State private var selected = -1
    
    @State var selectItem = ""
    var list: [String] = []
    let sendAction: (_ selectItem: String) -> ()
    
    
    var body: some View {
        VStack {
            Button {
                withAnimation(){
                    isPickerShowing.toggle()
                    temporary = selected
                }
            } label: {
                HStack {
                    Text(selectItem)
                        .font(Font.system(size: 16))
                        .foregroundStyle(Color.black)
                    Spacer()
                }
                .padding()
                .overlay(
                    RoundedRectangle(cornerRadius: 8.0)
                        .stroke(.originalRed, lineWidth: 1)
                )
            }
                
            if isPickerShowing {
                VStack {
                    Picker("", selection: $temporary){
                        ForEach(0..<list.count, id: \.self) { index in
                            HStack {
                                Text(list[index])
                                    .font(Font.system(size: 20))
                                    .frame(maxWidth: .infinity, alignment: .center)
                                Spacer()
                            }
                        }
                    }
                    .pickerStyle(.wheel)
                    .frame(height: 160)
                    
                    
                    HStack{
                        Button {
                            withAnimation(){
                                isPickerShowing.toggle()
                            }
                        }label: {
                            Text("キャンセル")
                                .font(Font.system(size: 20))
                                .foregroundStyle(.originalRed)
                        }
                        Spacer()
                        Button {
                            if temporary == -1 {
                                temporary = 0
                            }
                            selected = temporary
                            
                            //親VIEWへ引数を渡す
                            sendAction(list[selected])
                            
                            //ボタンラベル用
                            selectItem = list[selected]
                            
                            withAnimation() {
                                isPickerShowing.toggle()
                            }
                        }label: {
                            Text("OK")
                                .font(Font.system(size: 20))
                                .foregroundStyle(.originalRed)
                        }
                    }
                    .font(Font.system(size: 16))
                    .padding([.horizontal, .bottom])
                }
                .background {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white)
                        .shadow(radius: 5)
                }
                .padding(.horizontal)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
//        .background {
//            Color.black.opacity(0.01)
//                .edgesIgnoringSafeArea(.all)
//                .onTapGesture {
//                    withAnimation() {
//                        isPickerShowing.toggle()
//                    }
//                }
//        }
        Spacer()
    }
}

#Preview {
    WheelPickerView(list: [], sendAction: { _ in })
}
