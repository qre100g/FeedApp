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
    
    private typealias CommentsPresentationAdapter = LoadResourcePresentationAdapter<[ImageComment], CommentsViewAdapter>
    
    public static func commentsComposedWith(
        commentsLoader: @escaping () -> AnyPublisher<[ImageComment], Error>
    ) -> ListViewController {
        let presentationAdapter = CommentsPresentationAdapter(loader: commentsLoader)
        
        let commentsController = makeCommentsViewController(presentationAdapter: presentationAdapter, title: ImageCommentsPresenter.title)
        
        let presenter = LoadResourcePresenter<[ImageComment], CommentsViewAdapter>(
            resourceView: CommentsViewAdapter(controller: commentsController),
            loadingView: WeakRefVirtualProxy(commentsController),
            errorView: WeakRefVirtualProxy(commentsController),
            mapper: { ImageCommentsPresenter.map($0) }
        )
        presentationAdapter.presenter = presenter
        return commentsController
    }
    
    private static func makeCommentsViewController(
        presentationAdapter: CommentsPresentationAdapter,
        title: String
    ) -> ListViewController {
        let bundle = Bundle(for: ListViewController.self)
        let storyboard = UIStoryboard(name: "ImageComments", bundle: bundle)
        let feedController = storyboard.instantiateInitialViewController() as! ListViewController
        feedController.onRefresh = presentationAdapter.loadResource
        feedController.title = title
        return feedController
    }
}
