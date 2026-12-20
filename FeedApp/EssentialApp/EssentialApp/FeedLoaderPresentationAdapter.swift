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
    private let loader: () -> AnyPublisher<[FeedImage], Error>
    var presenter: FeedPresenter?
    private var cancellable: AnyCancellable?
    
    init(loader: @escaping () -> AnyPublisher<[FeedImage], Error>) {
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
