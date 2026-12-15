//
//  ContentView.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack (alignment: .leading, spacing: 24){
            
            //            getting
            VStack (alignment: .leading, spacing: 8){
                Text("Tuesday, Dec 15")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Image(systemName: "sun.max.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.orange)
                
                Text("Good morning.")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Here's what your day looks like.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            //        card
            VStack(alignment: .leading, spacing: 8) {
                Text("UP NEXT")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Text("Team meetings")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("10:00 - 11:00")
                    .font(.subheadline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.orange.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            VStack(alignment: .leading, spacing: 8){
                Text("FREE TIME")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Text("2 hours available")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("07:00 - 09:00")
                    .font(.subheadline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.green.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            
            Spacer()
            
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        
    }
    
    
    
    
}

#Preview {
    ContentView()
}
