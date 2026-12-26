//
//  ImageCommentsEndpoint.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import Foundation

public enum ImageCommentsEndpoint {
    case get(UUID)
    
    public func url(baseURL: URL) -> URL {
        switch self {
        case let .get(uuid):
            baseURL.appending(path: "v1/image/\(uuid.uuidString)/comments")
        }
    }
}
