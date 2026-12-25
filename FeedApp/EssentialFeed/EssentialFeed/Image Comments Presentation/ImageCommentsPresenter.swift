//
//  ImageCommentsPresenter.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import Foundation

public final class ImageCommentsPresenter {
    
    private init() {}
    
    public static var title: String {
        NSLocalizedString(
            "IMAGE_COMMENTS_VIEW_TITLE",
            tableName: "ImageComments",
            bundle: Bundle(for: ImageCommentsPresenter.self),
            comment: "Title for the comments view"
        )
    }

}
