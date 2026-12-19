//
//  FeedImageDataLoaderPresentationAdapter.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 12/07/26.
//

import Foundation
import EssentialFeed
import EssentialFeediOS
import Combine

final class FeedImageDataLoaderPresentationAdapter<
    View: FeedImageView,
    Image
>: FeedImageCellControllerDelegate where View.Image == Image {
    private let model: FeedImage
    private let imageLoader: (URL) -> FeedImageDataLoader.Publisher
    private var cancellable: Cancellable?
    
    var presenter: FeedImagePresenter<View, Image>?
    
    init(loader: @escaping (URL) -> FeedImageDataLoader.Publisher, model: FeedImage) {
        self.imageLoader = loader
        self.model = model
    }
    
    func didRequestImage() {
        let model = self.model
        presenter?.didStartImageLoadingData(for: model)
        
        cancellable = imageLoader(model.url)
            .dispatchOnMainQueue()
            .sink { [weak self] result in
                switch result {
                case let .failure(error):
                    self?.presenter?.didFinishLoadingImageData(with: error, for: model)
                default:
                    break
                }
            } receiveValue: { [weak self] data in
                self?.presenter?.didFinishLoadingImageData(with: data, for: model)
                
            }
    }
    
    func didCancelImageRequest() {
        cancellable?.cancel()
    }
}
