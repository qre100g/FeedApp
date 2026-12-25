//
//  ImageCommentCell+TestHelpers.swift
//  EssentialApp
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import UIKit
import EssentialFeediOS

extension ImageCommentCell {
    
    var username: String? {
        usernameLabel.text
    }
    
    var message: String? {
        messageLabel.text
    }
    
    var date: String? {
        dateLabel.text
    }
}
