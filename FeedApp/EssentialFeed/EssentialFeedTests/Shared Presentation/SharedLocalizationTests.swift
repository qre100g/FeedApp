//
//  SharedLocalizationTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 23/12/26.
//

import XCTest
import EssentialFeed

final class SharedLocalizationTests: XCTestCase {

    func test_localizedStrings_haveKeysAndValuesForAllSupportedLocalizations() {
        let table = "Shared"
        let presentationBundle = Bundle(for: LoadResourcePresenter<Any, DummyView>.self)
        
        assertLocalizedStrings(bundle: presentationBundle, table: table)
    }
    
    // MARK: - Helpers
    
    private struct DummyView: ResourceView {
        func display(_ viewModel: Any) {}
    }
}
