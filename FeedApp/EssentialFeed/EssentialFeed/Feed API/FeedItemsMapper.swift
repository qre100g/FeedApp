//
//  FeedItemsMapper.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 13/06/26.
//

import Foundation

public struct FeedItemsMapper {
    
    private struct Root: Decodable {
        var items: [RemoteFeedItem]
        
        var feed: [FeedImage] {
            items.map { $0.feedImage }
        }
    }
    
    public enum Error: Swift.Error {
        case invalidData
    }
    
    private struct RemoteFeedItem: Decodable {
        let id: UUID
        let description: String?
        let location: String?
        let image: URL
        
        var feedImage: FeedImage {
            FeedImage(id: id, description: description, location: location, url: image)
        }
    }
    
    public static func map(data: Data, from response: HTTPURLResponse) throws -> [FeedImage] {
        guard
            response.isOK,
            let root = try? JSONDecoder().decode(Root.self, from: data)
        else {
            throw Error.invalidData
        }

        return root.feed
    }
}
