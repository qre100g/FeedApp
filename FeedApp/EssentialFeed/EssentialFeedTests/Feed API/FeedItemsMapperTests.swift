//
//  FeedItemsMapperTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 20/12/26.
//

import XCTest
import EssentialFeed

class FeedItemsMapperTests: XCTestCase {
    
    func test_map_throwsErrorOnNon200HTTPClientResponse() throws {
        let samples = [199, 201, 300, 400, 500]
        let data = makeJSON([])
        
        try samples.enumerated().forEach { index, code in
            XCTAssertThrowsError(
                try FeedItemsMapper.map(data: data, from: HTTPURLResponse(code: code)),
                "Expected to throw error for code - \(code)"
            )
        }
    }
    
    func test_load_deliversErrorOn200HTTPResponseWithInvalidJSONData() {
        let invalidJSON = Data("invalid json".utf8)
        
        XCTAssertThrowsError(try FeedItemsMapper.map(data: invalidJSON, from: HTTPURLResponse(code: 200)))
    }
    
    func test_load_deliversEmptyItemsOn200HTTPResponseWithValidEmptyJSONData() throws {
        let validEmptyJSON = makeJSON([])
        
        let items = try FeedItemsMapper.map(data: validEmptyJSON, from: HTTPURLResponse(code: 200))
        XCTAssertEqual(items, [], "Expected empty items, instead got \(items)")
    }
    
    func test_load_deliversItemsOnValidJSONData() throws {
        let item1 = makeItem(id: UUID(), description: "a description", location: "a location", imageURL: URL(string: "https://a-url.com")!)
        let item2 = makeItem(id: UUID(), imageURL: URL(string: "https://a-url.com")!)
        let expectedModels = [item1.model, item2.model]
        let json = makeJSON([item1.json, item2.json])
        
        let receivedModels = try FeedItemsMapper.map(data: json, from: HTTPURLResponse(code: 200))
        
        XCTAssertEqual(receivedModels, expectedModels, "Expected empty items, instead got \(expectedModels)")
    }
    
    
    // MARK: - Helpers
    
    private func makeJSON(_ items: [[String: Any]]) -> Data {
        let itemsJSON = ["items": items]
        let jsonData = try! JSONSerialization.data(withJSONObject: itemsJSON)
        return jsonData
    }
    
    private func makeItem(
        id: UUID,
        description: String? = nil,
        location: String? = nil,
        imageURL: URL
    ) -> (model: FeedImage, json: [String: Any]) {
        let model = FeedImage(id: id, description: description, location: location, url: imageURL)
        let json = [
            "id": id.uuidString,
            "description": description,
            "location": location,
            "image": imageURL.absoluteString
        ].compactMapValues { $0 }
        
        return (model, json)
    }
    
}

extension HTTPURLResponse {
    convenience init(code: Int) {
        self.init(url: anyURL(), statusCode: code, httpVersion: nil, headerFields: nil)!
    }
}
