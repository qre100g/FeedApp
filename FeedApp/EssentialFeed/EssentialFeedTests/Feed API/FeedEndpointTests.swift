//
//  FeedEndpointTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import XCTest
import Foundation
import EssentialFeed

class FeedEndpointTests: XCTest {
    func test_feed_endpointURL() {
        let baseURL = URL(string: "http://base-url.com")!
        
        let received = FeedEndpoint.get.url(baseURL: baseURL)
        let expected = URL(string: "http://base-url.com/v1/feed")!
        
        XCTAssertEqual(received, expected)
    }
}
