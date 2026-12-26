//
//  FeedEndpoint.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import Foundation

public enum FeedEndpoint {
    case get
    
    public func url(baseURL: URL) -> URL {
        switch self {
        case .get:
            baseURL.appending(path: "/v1/feed")
        }
    }
    
}
