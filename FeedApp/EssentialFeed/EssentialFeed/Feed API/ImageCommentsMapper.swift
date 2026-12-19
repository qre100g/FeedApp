//
//  ImageCommentsMapper.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 19/12/26.
//

import Foundation

struct ImageCommentsMapper {
    
    private struct Root: Decodable {
        var items: [RemoteFeedItem]
    }
    
    static func map(data: Data, from response: HTTPURLResponse) throws -> [RemoteFeedItem] {
        guard
            isOK(response),
            let items = try? JSONDecoder().decode(Root.self, from: data).items
        else {
            throw RemoteImageCommentsLoader.Error.invalidData
        }

        return items
    }
    
    private static func isOK(_ response: HTTPURLResponse) -> Bool {
        (200...299).contains(response.statusCode)
    }
}
