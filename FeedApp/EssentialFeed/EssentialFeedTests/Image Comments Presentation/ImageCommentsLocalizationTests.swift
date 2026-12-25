//
//  ImageCommentsLocalizationTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import XCTest
import EssentialFeed

final class ImageCommentsLocalizationTests: XCTestCase {

    func test_localizedStrings_haveKeysAndValuesForAllSupportedLocalizations() {
        let table = "ImageComments"
        let presentationBundle = Bundle(for: ImageCommentsPresenter.self)
        
        assertLocalizedStrings(bundle: presentationBundle, table: table)
    }
}
