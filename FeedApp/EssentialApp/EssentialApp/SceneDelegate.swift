//
//  SceneDelegate.swift
//  EssentialApp
//
//  Created by Mukesh Kondreddy on 06/08/26.
//

import CoreData
import UIKit
import EssentialFeed
import EssentialFeediOS
import Combine

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    
    private lazy var httpClient: HTTPClient = {
        URLSessionHTTPClient(session: URLSession(configuration: .ephemeral))
    }()
    
    private lazy var store: FeedStore & FeedImageDataStore = {
        let localStoreURL = NSPersistentContainer.defaultDirectoryURL().appending(path: "feed-store.sqlite")
        return try! CoreDataFeedStore(storeURL: localStoreURL)
    }()
    
    private lazy var localFeedLoader: LocalFeedLoader = {
        LocalFeedLoader(store: store, currentDate: Date.init)
    }()
    
    private lazy var localImageLoader: LocalFeedImageDataLoader = {
        LocalFeedImageDataLoader(store: store)
    }()
    
    private lazy var navigationController = UINavigationController(
       rootViewController: FeedUIComposer.feedComposedWith(
           feedLoader: makeRemoteFeedLoaderWithFallback,
           imageLoader: makeFeedImageDataLoaderWithFallback,
           onSelection: showComments))
    
    private lazy var baseURL = URL(string: "https://ile-api.essentialdeveloper.com/essential-feed")!
    
    var commentsController: ListViewController?
    
    convenience init(httpClient: HTTPClient, store: FeedStore & FeedImageDataStore) {
        self.init()
        self.httpClient = httpClient
        self.store = store
    }

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let scene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: scene)
        configureWindow()
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        localFeedLoader.validateCache { _ in }
    }
    
    func configureWindow() {
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
    }
    
    private func makeRemoteFeedLoaderWithFallback() -> AnyPublisher<[FeedImage], Error> {
        let remoteURL = baseURL.appending(path: "/v1/feed")
        return httpClient
            .getPublisher(for: remoteURL)
            .tryMap(FeedItemsMapper.map)
            .saveToCache(cache: localFeedLoader)
            .fallback(to: localFeedLoader.loadPublisher)
    }
    
    private func makeFeedImageDataLoaderWithFallback(url: URL) -> AnyPublisher<Data, Error> {
        return localImageLoader
            .loadPublisher(for: url)
            .fallback(to: remoteImageDataLoader, for: url)
            .saveToCache(cache: localImageLoader, for: url)
    }
    
    private func remoteImageDataLoader(for url: URL) -> AnyPublisher<Data, Error> {
        httpClient
            .getPublisher(for: url)
            .tryMap(FeedImageDataMapper.map)
            .eraseToAnyPublisher()
    }
    
    private func makeRemoteCommentsLoader(url: URL) -> () -> AnyPublisher<[ImageComment], Error> {
        return { [httpClient] in
            return httpClient
                .getPublisher(for: url)
                .tryMap(ImageCommentsMapper.map)
                .eraseToAnyPublisher()
        }
    }
    
    private func showComments(for image: FeedImage) {
        let url = baseURL.appending(path: "/v1/image/\(image.id)/comments")
        
        NSLog("##$$ - Comments URL - \(url.absoluteString)")
        
        let comments = CommentsUIComposer.commentsComposedWith(commentsLoader: makeRemoteCommentsLoader(url: url))
        self.commentsController = comments
        
        navigationController.pushViewController(comments, animated: true)
    }

}
