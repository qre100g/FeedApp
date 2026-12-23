//
//  FeedUIIntegrationTests+Localization.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 12/07/26.
//

import XCTest
import EssentialFeed

extension FeedUIIntegrationTests {
    
    struct DummyView: ResourceView {
        typealias ResourceViewModel = String
        
        func display(_ viewModel: String) {}
    }
    
    var feedTitle: String {
        FeedPresenter.title
    }
    
    var loadError: String {
        LoadResourcePresenter<String, DummyView>.loadError
    }

}
