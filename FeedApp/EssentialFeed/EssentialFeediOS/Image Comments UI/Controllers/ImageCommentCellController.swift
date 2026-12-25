//
//  ImageCommentCellController.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import UIKit
import EssentialFeed

public final class ImageCommentCellController: CellController{
    private let model: ImageCommentViewModel

    public init(model: ImageCommentViewModel) {
        self.model = model
    }
    
    public func view(in tableView: UITableView) -> UITableViewCell {
        let cell: ImageCommentCell = tableView.dequeueReusableCell()
        cell.usernameLabel.text = model.username
        cell.messageLabel.text = model.message
        cell.dateLabel.text = model.date
        return cell
    }
    
    public func preload() {}
    
    public func cancel() {}
}

