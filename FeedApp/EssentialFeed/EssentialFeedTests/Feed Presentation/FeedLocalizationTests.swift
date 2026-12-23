//
//  FeedLocalizationTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 12/07/26.
//

import XCTest
import EssentialFeed

final class FeedLocalizationTests: XCTestCase {

    func test_localizedStrings_haveKeysAndValuesForAllSupportedLocalizations() {
        let table = "Feed"
        let presentationBundle = Bundle(for: FeedPresenter.self)
        
        assertLocalizedStrings(bundle: presentationBundle, table: table)
    }
}
