//
//  CombineHelpers.swift
//  EssentialApp
//
//  Created by Mukesh Kondreddy on 19/12/26.
//

import Combine
import Foundation
import EssentialFeed

extension Publisher where Output == [FeedImage] {
    func saveToCache(cache: FeedCache) -> AnyPublisher<Output, Failure> {
        handleEvents(receiveOutput: { feed in
            cache.saveIgnoreResult(feed)
        }).eraseToAnyPublisher()
    }
}

extension Publisher where Output == Data {
    func saveToCache(cache: FeedImageDataCache, for url: URL) -> AnyPublisher<Output, Failure> {
        handleEvents(receiveOutput: { data in
            cache.saveIgnoringResult(data, for: url)
        }).eraseToAnyPublisher()
    }
}

private extension FeedCache {
    func saveIgnoreResult(_ feed: [FeedImage]) {
        save(feed) { _ in }
    }
}

extension FeedImageDataCache {
    func saveIgnoringResult(_ data: Data, for url: URL) {
        save(data, for: url) { _ in }
    }
}

extension Publisher {
    func fallback(to loader: @escaping () -> AnyPublisher<Output, Failure>) -> AnyPublisher<Output, Failure> {
        self.catch { _ in loader() }.eraseToAnyPublisher()
    }
}

extension Publisher {
    func fallback(to loader: @escaping (URL) -> AnyPublisher<Output, Failure>, for url: URL) -> AnyPublisher<Output, Failure> {
        self.catch { _ in loader(url) }.eraseToAnyPublisher()
    }
}

extension Publisher {
    func dispatchOnMainQueue() -> AnyPublisher<Output, Failure> {
        return self.receive(on: DispatchQueue.immediateWhenOnMainQueueScheduler).eraseToAnyPublisher()
    }
}
