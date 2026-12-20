//
//  SharedTestHelpers.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 21/06/26.
//

import Foundation

func anyNSError() -> NSError {
    NSError(domain: "any error", code: 1)
}

func anyURL() -> URL {
    URL(string: "https://any-url.com")!
}

func anyData() -> Data {
    Data("anyData".utf8)
}

func makeJSON(_ items: [[String: Any]]) -> Data {
    let itemsJSON = ["items": items]
    let jsonData = try! JSONSerialization.data(withJSONObject: itemsJSON)
    return jsonData
}


extension HTTPURLResponse {
    convenience init(code: Int) {
        self.init(url: anyURL(), statusCode: code, httpVersion: nil, headerFields: nil)!
    }
}


