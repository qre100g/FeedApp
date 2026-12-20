//
//  RemoteLoaderTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 20/12/26.
//

import XCTest
import EssentialFeed

final class RemoteLoaderTests: XCTestCase {

    func test_init_doesNotRequestDataFromURL() {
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
    
    func test_load_deliversErrorOnMapperError() {
        let (sut, client) = makeSUT(mapper: { _, _ in
            throw anyNSError()
        })

        expect(sut, toCompleteWithResult: failure(.invalidData)) {
            client.complete(withStatusCode: 200, data: anyData())
        }
    }
    
    func test_load_deliversMappedResource() {
        let resouce = "a message"
        let (sut, client) = makeSUT(mapper: { data, _ in String(data: data, encoding: .utf8)! })
        
        expect(sut, toCompleteWithResult: .success(resouce)) {
            client.complete(withStatusCode: 200, data: Data(resouce.utf8))
        }
    }
    
    func test_load_doesNotDeliverResultsOnSUTDeallocation() {
        let client = HTTPClientSpy()
        
        var sut: RemoteLoader<String>? = RemoteLoader<String>(url: URL(string: "https://a-url.com")!, client: client, mapper: { _, _ in "any" })
        
        var capturedResults = [RemoteLoader<String>.Result]()
        sut?.load() { capturedResults.append($0) }
        
        sut = nil
        client.complete(withStatusCode: 200, data: Data("any".utf8))
        
        XCTAssertTrue(capturedResults.isEmpty)
    }
    
    // MARK: - Private Helpers
    
    private func makeSUT(
        url: URL = URL(string: "https://example.com")!,
        mapper: @escaping RemoteLoader<String>.Mapper = {_, _ in "any" },
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> (RemoteLoader<String>, HTTPClientSpy) {
        let client = HTTPClientSpy()
        let sut = RemoteLoader<String>(url: url, client: client, mapper: mapper)
        trackMemoryLeaks(client, file: file, line: line)
        trackMemoryLeaks(sut, file: file, line: line)
        return (sut, client)
    }
    
    private func expect(
        _ sut: RemoteLoader<String>,
        toCompleteWithResult expectedResult: RemoteLoader<String>.Result,
        when action: @escaping () -> Void,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let expectation = expectation(description: "Wait for load to complete")
        sut.load() { result in
            switch (expectedResult, result) {
            case let (.success(expectedItems), .success(actualItems)):
                XCTAssertEqual(expectedItems, actualItems, file: file, line: line)
            case let (.failure(expectedError as RemoteLoader<String>.Error), .failure(actualError as RemoteLoader<String>.Error)):
                XCTAssertEqual(expectedError, actualError)
            default:
                XCTFail("Expected result \(expectedResult) got \(result) instead.", file: file, line: line)
            }
            expectation.fulfill()
        }
        
        action()
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    private func failure(_ error: RemoteLoader<String>.Error) -> RemoteLoader<String>.Result {
        .failure(error)
    }
}
