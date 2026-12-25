//
//  ImageCommentCell.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import UIKit

public final class ImageCommentCell: UITableViewCell {
    @IBOutlet private(set) public var usernameLabel: UILabel!
    @IBOutlet private(set) public var messageLabel: UILabel!
    @IBOutlet private(set) public var dateLabel: UILabel!
    
    var onReuse: (() -> Void)?
    
    override public func prepareForReuse() {
        super.prepareForReuse()

        onReuse?()
    }
}
