//
//  FeedImageDataMapperTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 20/12/26.
//

import XCTest
import EssentialFeed

final class FeedImageDataMapperTests: XCTestCase {
    func test_map_throwsErrorOnNon200HTTPResponse() throws {
        let samples = [199, 201, 300, 400, 500]
        
        try samples.forEach { code in
            XCTAssertThrowsError(try FeedImageDataMapper.map(data: anyData(), from: HTTPURLResponse(code: code)))
        }
    }
    
    func test_map_throwsErrorOn200HTTPResponseWithEmptyData() {
        XCTAssertThrowsError(try FeedImageDataMapper.map(data: Data(), from: HTTPURLResponse(code: 200)))
    }
    
    func test_map_deliversNonEmptyDataOn200HTTPResponse() {
        let data = anyData()
        
        XCTAssertEqual(try FeedImageDataMapper.map(data: data, from: HTTPURLResponse(code: 200)), data)
    }
    
}
