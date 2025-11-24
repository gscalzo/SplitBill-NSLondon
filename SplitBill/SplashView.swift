//
//  SplashView.swift
//  SplitBill
//
//  Created by Antigravity AI
//

import SwiftUI

struct SplashView: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color("KillBillYellow")
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Image("SplashIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200, height: 200)
                
                VStack(spacing: 8) {
                    Text("Split your Bill:")
                        .font(.system(size: 32, weight: .bold))
                    Text("the easiest way")
                        .font(.system(size: 32, weight: .bold))
                    Text("of paying at the")
                        .font(.system(size: 32, weight: .bold))
                    Text("restaurant")
                        .font(.system(size: 32, weight: .bold))
                }
                .foregroundStyle(Color("KillBillBlack"))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                
                Spacer()
            }
        }
        .onAppear {
            // Dismiss the splash screen after 5 seconds
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                withAnimation {
                    isPresented = false
                }
            }
        }
    }
}

#Preview {
    SplashView(isPresented: .constant(true))
}
