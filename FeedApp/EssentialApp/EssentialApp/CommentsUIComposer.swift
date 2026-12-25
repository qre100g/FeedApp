//
//  CommentsUIComposer.swift
//  EssentialApp
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import UIKit
import EssentialFeed
import EssentialFeediOS
import Combine

public enum CommentsUIComposer {
    
    private typealias FeedPresentationAdapter = LoadResourcePresentationAdapter<[FeedImage], FeedViewAdapter>
    
    public static func feedComposedWith(
        feedLoader: @escaping () -> AnyPublisher<[FeedImage], Error>,
        imageLoader: @escaping (URL) -> FeedImageDataLoader.Publisher
    ) -> ListViewController {
        let presentationAdapter = FeedPresentationAdapter(loader: feedLoader)
        
        let feedController = makeFeedViewController(presentationAdapter: presentationAdapter, title: ImageCommentsPresenter.title)
        
        let presenter = LoadResourcePresenter<[FeedImage], FeedViewAdapter>(
            resourceView: FeedViewAdapter(controller: feedController, loader: imageLoader),
            loadingView: WeakRefVirtualProxy(feedController),
            errorView: WeakRefVirtualProxy(feedController),
            mapper: FeedPresenter.map
        )
        presentationAdapter.presenter = presenter
        return feedController
    }
    
    private static func makeFeedViewController(
        presentationAdapter: FeedPresentationAdapter,
        title: String
    ) -> ListViewController {
        let bundle = Bundle(for: ListViewController.self)
        let storyboard = UIStoryboard(name: "Feed", bundle: bundle)
        let feedController = storyboard.instantiateInitialViewController() as! ListViewController
        feedController.onRefresh = presentationAdapter.loadResource
        feedController.title = title
        return feedController
    }
}
