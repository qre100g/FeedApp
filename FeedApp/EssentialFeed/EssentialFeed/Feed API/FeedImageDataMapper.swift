//
//  FeedImageDataMapper.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 20/12/26.
//

import Foundation

public struct FeedImageDataMapper {
    
    public enum Error: Swift.Error {
        case invalidData
    }
    
    public static func map(data: Data, from response: HTTPURLResponse) throws -> Data {
        guard
            response.isOK && !data.isEmpty
        else {
            throw Error.invalidData
        }

        return data
    }
}
