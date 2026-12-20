//
//  ImageCommentsMapperTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 20/12/26.
//

import XCTest
import Foundation
import EssentialFeed

final class ImageCommentsMapperTests: XCTestCase {
    
    func test_map_throwsErrorOnNon2xxHTTPClientResponse() throws {
        let samples = [199, 300, 400, 500]
        let data = makeJSON([])
        
        try samples.enumerated().forEach { index, code in
            XCTAssertThrowsError(try ImageCommentsMapper.map(data: data, from: HTTPURLResponse(code: code)))
        }
    }
    
    func test_map_throwsErrorOn2xxHTTPResponseWithInvalidJSONData() throws {
        let samples = [200, 201, 250, 299]
        let invalidJSON = Data("invalid json".utf8)
        
        try samples.enumerated().forEach { index, code in
            XCTAssertThrowsError(try ImageCommentsMapper.map(data: invalidJSON, from: HTTPURLResponse(code: code)))
        }
    }
    
    func test_map_deliversEmptyItemsOn2xxHTTPResponseWithValidEmptyJSONData() throws {
        let validEmptyJSON = makeJSON([])
        
        let samples = [200, 201, 250, 299]
        try samples.enumerated().forEach { index, code in
            let items = try ImageCommentsMapper.map(data: validEmptyJSON, from: HTTPURLResponse(code: code))
            XCTAssertEqual(items, [], "Expected empty items but got instead \(items)")
        }
    }
    
    func test_map_deliversItemsOnValidJSONData() throws {
        let comment1 = makeComment(id: UUID(), message: "a message", createdAt: (Date(timeIntervalSince1970: 1598627222), "2020-08-28T15:07:02+00:00"), username: "a username")
        
        let comment2 = makeComment(id: UUID(), message: "another message", createdAt: (Date(timeIntervalSince1970: 1577881882), "2020-01-01T12:31:22+00:00"), username: "another username")
        
        let json = makeJSON([comment1.json, comment2.json])
        let samples = [200, 201, 250, 299]
        try samples.enumerated().forEach { index, code in
            let items = try ImageCommentsMapper.map(data: json, from: HTTPURLResponse(code: code))
            XCTAssertEqual(items, [comment1.model, comment2.model], "Expected empty items but got instead \(items)")
        }
    }
    
    // MARK: - Private Helpers
    
    private func makeSUT(
        url: URL = URL(string: "https://example.com")!,
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> (RemoteImageCommentsLoader, HTTPClientSpy) {
        let client = HTTPClientSpy()
        let sut = RemoteImageCommentsLoader(url: url, client: client)
        trackMemoryLeaks(client, file: file, line: line)
        trackMemoryLeaks(sut, file: file, line: line)
        return (sut, client)
    }
    
    private func expect(
        _ sut: RemoteImageCommentsLoader,
        toCompleteWithResult expectedResult: RemoteImageCommentsLoader.Result,
        when action: @escaping () -> Void,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let expectation = expectation(description: "Wait for load to complete")
        sut.load() { result in
            switch (expectedResult, result) {
            case let (.success(expectedItems), .success(actualItems)):
                XCTAssertEqual(expectedItems, actualItems, file: file, line: line)
            case let (.failure(expectedError as RemoteImageCommentsLoader.Error), .failure(actualError as RemoteImageCommentsLoader.Error)):
                XCTAssertEqual(expectedError, actualError)
            default:
                XCTFail("Expected result \(expectedResult) got \(result) instead.", file: file, line: line)
            }
            expectation.fulfill()
        }
        
        action()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    private func makeComment(
        id: UUID,
        message: String,
        createdAt: (date: Date, isoString: String),
        username: String
    ) -> (model: ImageComment, json: [String: Any]) {
        let model = ImageComment(id: id, message: message, createdAt: createdAt.date, username: username)
        let json: [String: Any] = [
            "id": id.uuidString,
            "message": message,
            "created_at": createdAt.isoString,
            "user": [
                "username": username
            ]
        ]
        
        return (model, json)
    }
    
    private func makeJSON(_ items: [[String: Any]]) -> Data {
        let itemsJSON = ["items": items]
        let jsonData = try! JSONSerialization.data(withJSONObject: itemsJSON)
        return jsonData
    }
}
