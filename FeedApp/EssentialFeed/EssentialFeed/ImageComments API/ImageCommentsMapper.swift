//
//  ImageCommentsMapper.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 19/12/26.
//

import Foundation

public struct ImageCommentsMapper {
    
    private struct Root: Decodable {
        var items: [RemoteImageCommentItem]
        
        var comments: [ImageComment] {
            items.map { $0.imageComment }
        }
    }
    
    private struct RemoteImageCommentItem: Decodable {
        let id: UUID
        let message: String
        let created_at: Date
        let author: Author
        
        var imageComment: ImageComment {
            ImageComment(id: id, message: message, createdAt: created_at, username: author.username)
        }
    }

    private struct Author: Decodable {
        let username: String
    }
    
    public enum Error: Swift.Error {
        case invalidData
    }
    
    public static func map(data: Data, from response: HTTPURLResponse) throws -> [ImageComment] {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard
            isOK(response),
            let root = try? decoder.decode(Root.self, from: data)
        else {
            throw Error.invalidData
        }

        return root.comments
    }
    
    private static func isOK(_ response: HTTPURLResponse) -> Bool {
        (200...299).contains(response.statusCode)
    }
}
