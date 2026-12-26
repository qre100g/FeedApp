//
//  FeedViewAdapter.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 12/07/26.
//

import UIKit
import EssentialFeed
import EssentialFeediOS

final class FeedViewAdapter: ResourceView {
    
    private weak var controller: ListViewController?
    private let loader: (URL) -> FeedImageDataLoader.Publisher
    private let onSelection: (FeedImage) -> Void
    
    private typealias ImageDataPresentationAdapter = LoadResourcePresentationAdapter<Data, WeakRefVirtualProxy<FeedImageCellController>>
    
    init(controller: ListViewController?, loader: @escaping (URL) -> FeedImageDataLoader.Publisher, onSelection: @escaping (FeedImage) -> Void) {
        self.controller = controller
        self.loader = loader
        self.onSelection = onSelection
    }
    
    func display(_ viewModel: FeedViewModel) {
        controller?.display(viewModel.feed.map { model in
            
            let adapter = ImageDataPresentationAdapter(loader: { self.loader(model.url) })
            let view = FeedImageCellController(
                model: FeedImagePresenter.map(model),
                delegate: adapter,
                onSelection: {[weak self] in self?.onSelection(model)}
            )
            
            let presenter = LoadResourcePresenter<Data, WeakRefVirtualProxy<FeedImageCellController>>(
                resourceView: WeakRefVirtualProxy(view),
                loadingView: WeakRefVirtualProxy(view),
                errorView: WeakRefVirtualProxy(view),
                mapper: UIImage.tryMake)
            
            adapter.presenter = presenter
            
            return CellController(id: model, view)
        })
    }
}

extension UIImage {
    
    private struct InvalidImageData: Error {}
    
    static func tryMake(_ data: Data) throws -> UIImage {
        guard let image = UIImage(data: data) else {
            throw InvalidImageData()
        }
        return image
    }
    
}

