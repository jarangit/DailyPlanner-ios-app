//
//  ActivityCategory.swift
//  DailyPlanner
//
//  Created by Jaran Donchaaim on 15/12/2569 BE.
//
import Foundation

enum ActivityCategory: String, CaseIterable{
    case work
    case personal
    
    var displayName: String {
        switch self {
        case .work:
            return "Work"
        case .personal:
            return "Personal"
            
        }
    }
    
    var iconName: String{
        switch self {
        case .work:
            return "briefcase"
        case .personal:
            return "person"
        }
    }
    
}
