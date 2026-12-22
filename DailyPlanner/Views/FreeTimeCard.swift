//
//  FreetimeCard.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 21/12/2569 BE.
//

import SwiftUI

struct FreeTimeCard: View {
    
    let interval: DateInterval
    let now: Date
    
    //    devired values
    
    private var remainingMinutes: Int {
        max(
            0,
            Int(
                ceil(
                    interval.end
                        .timeIntervalSince(now) / 60
                )
            )
        )
    }
    
    private var remainingText: String {
        
        let hours = remainingMinutes /  60
        let minutes = remainingMinutes % 60
        
        if hours == 0 {
            return "\(minutes) min"
        }
        
        if minutes == 0 {
            return "\(hours) hr"
        }
        
        return "\(hours) hr \(minutes) min"
    }
    
    //    view
    var body: some View {
        DSCard(
            background: AppColors.freeTimeSurface
        ){
            VStack(
                alignment: .leading,
                spacing: AppSpacing.sm
            ){
                Label(
                    "Free time",
                    systemImage: "clock"
                )
                .font(AppTypography.label)
                .foregroundStyle(AppColors.freeTime)
                
                Text(remainingText)
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)
                HStack(spacing: AppSpacing.xs) {
                    
                    Text("Available until")
                    
                    Text(
                        interval.end,
                        format: .dateTime.hour().minute()
                    )
                }
                .font(AppTypography.secondary)
                .foregroundStyle(AppColors.textSecondary)
                
            }
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
        }
    }
}

#Preview("Free time") {
    let now = Date(timeIntervalSince1970: 1_766_000_000)
    let interval = DateInterval(
        start: now,
        end: now.addingTimeInterval(135 * 60)
    )

    FreeTimeCard(
        interval: interval,
        now: now
    )
    .padding()
}
