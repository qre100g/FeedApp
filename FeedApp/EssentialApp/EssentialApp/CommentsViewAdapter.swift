//
//  CommentsViewAdapter.swift
//  EssentialApp
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import UIKit
import EssentialFeed
import EssentialFeediOS

final class CommentsViewAdapter: ResourceView {
    private weak var controller: ListViewController?
    
    init(controller: ListViewController?) {
        self.controller = controller
    }
    
    func display(_ viewModel: ImageCommentsViewModel) {
        controller?.display(viewModel.comments.map { comment in
            CellController(id: UUID(), ImageCommentCellController(model: comment))
        })
    }
}
