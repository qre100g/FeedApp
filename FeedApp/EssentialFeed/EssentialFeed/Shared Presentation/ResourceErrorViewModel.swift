//
//  ResourceErrorViewModel.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/07/26.
//

public struct ResourceErrorViewModel {
    public let message: String?
    
    static var noError: Self {
        ResourceErrorViewModel(message: nil)
    }
    
    static func error(message: String) -> Self {
        ResourceErrorViewModel(message: message)
    }
}
