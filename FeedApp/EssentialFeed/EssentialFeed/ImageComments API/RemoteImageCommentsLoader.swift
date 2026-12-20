//
//  RemoteImageCommentsLoader.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 19/12/26.
//

import Foundation

public class RemoteImageCommentsLoader {
    let client: HTTPClient
    let url: URL
    
    public enum Error: Swift.Error {
        case connectivity
        case invalidData
    }
    
    public typealias Result = Swift.Result<[ImageComment], Swift.Error>
    
    public init(url: URL, client: HTTPClient) {
        self.url = url
        self.client = client
    }

    public func load(completion: @escaping (Result) -> Void) {
        client.get(from: url) { [weak self] result in
            guard self != nil else { return }

            switch result {
            case let .success((data, response)):
                completion(RemoteImageCommentsLoader.map(data: data, from: response))
            case .failure:
                completion(.failure(Error.connectivity))
            }
        }
    }
    
    private static func map(data: Data, from response: HTTPURLResponse) -> Result {
        do {
            return .success(try ImageCommentsMapper.map(data: data, from: response))
        } catch {
            return .failure(error)
        }
    }
}
