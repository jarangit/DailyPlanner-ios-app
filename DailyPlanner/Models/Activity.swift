//
//  Activity.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//

import Foundation

struct Activity {
    let id: UUID
    var title: String
    var startTime: Date
    var endTime: Date
    var category: ActivityCategory
    var note: String?
    var isCompleted: Bool
    
    //    init
    init(
        id: UUID = UUID(),
        title: String,
        startTime: Date,
        endTime: Date,
        category:ActivityCategory,
        note:String? = nil,
        isCompleted: Bool = false
    ){
        self.id = id
        self.title = title
        self.startTime = startTime
        self.endTime = endTime
        self.category = category
        self.note = note
        self.isCompleted = isCompleted
    }
    
    // MARK: - Computed Properties
    var durationMinutes:Int{
        Int(endTime.timeIntervalSince(startTime) / 60)
    }
    
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && endTime > startTime
        
    }
    
    //    medthods
    
    func isInProgress(at date: Date) -> Bool {
        isValid &&
        startTime <= date &&
        date < endTime &&
        !isCompleted
    }
    
    func isUpcoming(at date: Date) -> Bool {
        isValid &&
        startTime > date &&
        !isCompleted
    }
    
    mutating func markAsCompleted() {
        isCompleted = true
    }
}
