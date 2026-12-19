//
//  LoadFeedImageCommentsFromRemoteUseCaseTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 19/12/26.
//

import XCTest
import Foundation
import EssentialFeed

final class LoadFeedImageCommentsFromRemoteUseCaseTests: XCTestCase {
    
    func test_init_doesNotRequestDateFromURL() {
        let (_, client) = makeSUT()
        
        XCTAssertTrue(client.requestedURLs.isEmpty)
    }
    
    func test_load_requestsDataFromURL() {
        let url = URL(string: "https://example.com")!
        let (sut, client) = makeSUT(url: url)
        
        sut.load() { _ in }
        
        XCTAssertEqual(client.requestedURLs, [url])
    }
    
    func test_load_deliversErrorOnClientError() {
        let (sut, client) = makeSUT()
        
        expect(sut, toCompleteWithResult: failure(.connectivity)) {
            let error = NSError(domain: "test", code: 0)
            client.complete(with: error)
        }
    }
    
    func test_load_deliversErrorOnNon2xxHTTPClientResponse() {
        let (sut, client) = makeSUT()

        let samples = [199, 300, 400, 500]
        let data = makeJSON([])
        samples.enumerated().forEach { index, code in
            expect(sut, toCompleteWithResult: failure(.invalidData)) {
                client.complete(withStatusCode: code, data: data, at: index)
            }
        }
    }
    
    func test_load_deliversErrorOn2xxHTTPResponseWithInvalidJSONData() {
        let (sut, client) = makeSUT()
        
        let samples = [200, 201, 250, 299]
        let invalidJSON = Data("invalid json".utf8)
        samples.enumerated().forEach { index, code in
            expect(sut, toCompleteWithResult: failure(.invalidData)) {
                client.complete(withStatusCode: code, data: invalidJSON, at: index)
            }
        }
    }
    
    func test_load_deliversEmptyItemsOn2xxHTTPResponseWithValidEmptyJSONData() {
        let (sut, client) = makeSUT()
        
        let validEmptyJSON = makeJSON([])
        
        let samples = [200, 201, 250, 299]
        samples.enumerated().forEach { index, code in
            expect(sut, toCompleteWithResult: .success([])) {
                client.complete(withStatusCode: code, data: validEmptyJSON, at: index)
            }
        }
    }
    
    func test_load_deliversItemsOnValidJSONData() {
        let (sut, client) = makeSUT()
        
        let comment1 = makeComment(id: UUID(), message: "a message", createdAt: (Date(timeIntervalSince1970: 1598627222), "2020-08-28T15:07:02+00:00"), username: "a username")
        
        let comment2 = makeComment(id: UUID(), message: "another message", createdAt: (Date(timeIntervalSince1970: 1577881882), "2020-01-01T12:31:22+00:00"), username: "another username")
        
        let json = makeJSON([comment1.json, comment2.json])
        let samples = [200, 201, 250, 299]
        samples.enumerated().forEach { index, code in
            expect(sut, toCompleteWithResult: .success([comment1.model, comment2.model])) {
                client.complete(withStatusCode: code, data: json, at: index)
            }
        }
    }
    
    func test_load_doesNotDeliverResultsOnSUTDeallocation() {
        let client = HTTPClientSpy()
        
        var sut: RemoteImageCommentsLoader? = RemoteImageCommentsLoader(url: URL(string: "https://a-url.com")!, client: client)
        
        var capturedResults = [RemoteImageCommentsLoader.Result]()
        sut?.load() { capturedResults.append($0) }
        
        sut = nil
        client.complete(withStatusCode: 200, data: makeJSON([]))
        
        XCTAssertTrue(capturedResults.isEmpty)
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
    
    private func failure(_ error: RemoteImageCommentsLoader.Error) -> RemoteImageCommentsLoader.Result {
        .failure(error)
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
