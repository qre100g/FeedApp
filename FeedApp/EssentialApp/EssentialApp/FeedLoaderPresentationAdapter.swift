//
//  FeedLoaderPresentationAdapter.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 12/07/26.
//

import EssentialFeed
import EssentialFeediOS
import Combine

final class FeedLoaderPresentationAdapter: FeedViewControllerDelegate {
    private let loader: () -> FeedLoader.Publisher
    var presenter: FeedPresenter?
    private var cancellable: AnyCancellable?
    
    init(loader: @escaping () -> FeedLoader.Publisher) {
        self.loader = loader
    }
    
    func didRequestFeedRefresh() {
        presenter?.didStartLoadingFeed()
        
        cancellable = loader()
            .dispatchOnMainQueue()
            .sink { [weak self] completion in
                switch completion {
                    case .finished: break
                    case let .failure(error): self?.presenter?.didFinishLoadingFeed(with: error)
                }
            } receiveValue: { [weak self] feed in
                self?.presenter?.didFinishLoadingFeed(with: feed)
            }
    }
}
