//
//  ImageCommentsMapper.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 19/12/26.
//

import Foundation

struct ImageCommentsMapper {
    
    private struct Root: Decodable {
        var items: [RemoteImageCommentItem]
    }
    
    private struct RemoteImageCommentItem: Decodable {
        let id: UUID
        let message: String
        let created_at: Date
        let user: User
        
        var imageComment: ImageComment {
            ImageComment(id: id, message: message, createdAt: created_at, username: user.username)
        }
    }

    private struct User: Decodable {
        let username: String
    }
    
    static func map(data: Data, from response: HTTPURLResponse) throws -> [ImageComment] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard
            isOK(response),
            let items = try? decoder.decode(Root.self, from: data).items
        else {
            throw RemoteImageCommentsLoader.Error.invalidData
        }

        return items.map { $0.imageComment }
    }
    
    private static func isOK(_ response: HTTPURLResponse) -> Bool {
        (200...299).contains(response.statusCode)
    }
}
