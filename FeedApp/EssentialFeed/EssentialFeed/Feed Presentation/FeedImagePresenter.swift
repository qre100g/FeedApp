//
//  FeedImagePresenter.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/07/26.
//

import Foundation

public final class FeedImagePresenter {
    
    public static func map(_ image: FeedImage) -> FeedImageViewModel {
        FeedImageViewModel(
            location: image.location,
            description: image.description)
    }
    
}
