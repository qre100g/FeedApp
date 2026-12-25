//
//  FeedImageViewModel.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/07/26.
//

public struct FeedImageViewModel {
    public let location: String?
    public let description: String?
    
    public var hasLocation: Bool {
        location != nil
    }
}
