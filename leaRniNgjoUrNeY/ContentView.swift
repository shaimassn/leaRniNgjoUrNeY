//
//  ContentView.swift
//  leaRniNgjoUrNeY
//
//  Created by Shaima Alnasser on 29/04/1447 AH.
//

import SwiftUI

// duration choice type
enum DurationType: String, CaseIterable, Identifiable{
    case week = "Week"
    case month = "Month"
    case year = "Year"
    var id: String { self.rawValue }
}

// viewModel1
class ViewModel1: ObservableObject {
    @Published var selectedDuration: DurationType? = .week
    @Published var topic: String = "Swift"
    //colors
    let accentColor = Color(red: 0.85, green: 0.4, blue: 0.15)
    let backgroundColor = Color.black
}

//components
struct DurationPicker: View {
    let duration: DurationType
    @Binding var selected: DurationType?
    @EnvironmentObject var viewM: ViewModel1
    var isSelected: Bool {
        selected == duration
    }
    var body: some View {
        Button {
            selected = duration
        } label: {
        Text(duration.rawValue)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 22)
                .fill(isSelected ? viewM.accentColor : Color.gray .opacity(0.3))
                    )
                
        }
    }
}

struct Fireicon: View {
    var body: some View {
        ZStack{
            Circle()
                .fill(Color(red: 0.2, green: 0.1, blue: 0.05))
                    .frame(width: 85, height: 85)
                    .overlay(
                        Circle().stroke(Color.orange .opacity(0.3),lineWidth: 1)
                    )
            Image(systemName: "flame.fill")
                .resizable()
                .scaledToFit()
                .foregroundColor(.white.opacity(0.9))
                .frame(width: 35, height: 35)
                    }
        }
       
    }
 // MAin onboardiing view
struct OnboardingView: View {
    @EnvironmentObject var viewM: ViewModel1
    var body: some View {
        ZStack{
            viewM.backgroundColor
                .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 40){
                Spacer().frame(height: 40)
                // fire icon and text
                VStack(spacing: 15){
                    Fireicon()
                    Text("Hello Learner")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                // Want ty learn
                VStack(alignment: .leading, spacing: 10){
                    Text("I want to learn")
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                    Text(viewM.topic)
                        .foregroundColor(.gray)
                        .font(.title3)
                        .padding(.bottom, 9)
                    
                    Rectangle()
                        .fill(Color.gray .opacity(0.5))
                        .frame(height: 1)
                    
                } .padding(.horizontal)
                // want to learn in a...
                
                VStack(alignment: .leading, spacing: 6){
                    Text("I want to learn it in a")
                        .foregroundColor(.white.opacity(0.9))
                        .font(.subheadline)
                    
                    HStack(spacing: 15) {
                        ForEach(DurationType.allCases){ duration in
                            DurationPicker(duration:duration,selected: $viewM.selectedDuration)
                        }
                    }
                    
                }.padding(.horizontal)
                
                Spacer()
                
                // lets start buttonm
                Button(action: {}) {
                    Text("Start learning")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewM.accentColor)
                        .cornerRadius(25)
                }.padding(.horizontal) .padding(.bottom, 30)
                
            }
            }
        }
    }
    
    
    struct ContentView: View {
        @StateObject var viewM = ViewModel1()
        
        var body: some View {
            OnboardingView()
                .environmentObject(viewM)
        }
        
    }
    
    #Preview {
        ContentView()
    }

