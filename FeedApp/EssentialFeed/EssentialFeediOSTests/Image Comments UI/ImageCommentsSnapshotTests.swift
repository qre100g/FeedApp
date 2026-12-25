//
//  ImageCommentsSnapshotTests.swift
//  EssentialFeed
//
//  Created by Mukesh Kondreddy on 25/12/26.
//

import XCTest
@testable import EssentialFeed
import EssentialFeediOS

final class ImageCommentsSnapshotTests: XCTestCase {
    
    func test_listWithComments() {
        let sut = makeSUT()
        
        sut.display(listWithComments())
        
        assert(snapshot: sut.snapshot(for: .iPhone8(style: .light)), named: "LIST_WITH_COMMENTS_light")
        assert(snapshot: sut.snapshot(for: .iPhone8(style: .dark)), named: "LIST_WITH_COMMENTS_dark")
        assert(snapshot: sut.snapshot(for: .iPhone8(style: .light, contentSize: .extraExtraExtraLarge)), named: "LIST_WITH_COMMENTS_light_extraExtraExtraLarge")
    }

    // MARK: - Helpers
    
    private func makeSUT() -> ListViewController {
        let bundle = Bundle(for: ListViewController.self)
        let storyboard = UIStoryboard(name: "ImageComments", bundle: bundle)
        let controller = storyboard.instantiateInitialViewController() as! ListViewController
        
        controller.loadViewIfNeeded()
        return controller
    }
    
    private func listWithComments() -> [CellController] {
        return [
            ImageCommentViewModel(
                message: "The East Side Gallery is an open-air gallery in Berlin. It consists of a series of murals painted directly on a 1,316 m long remnant of the Berlin Wall, located near the centre of Berlin, on Mühlenstraße in Friedrichshain-Kreuzberg. The gallery has official status as a Denkmal, or heritage-protected landmark.",
                date: "3 years ago",
                username: "a long long long long long long username"
            ),
            ImageCommentViewModel(
                message: "The gallery has official status as a Denkmal, or heritage-protected landmark.",
                date: "3 days ago",
                username: "a long long long username"
            ),
            ImageCommentViewModel(message: "a long long long message", date: "3 sec ago", username: "a username")
        ].map { model in
            CellController(id: UUID(), ImageCommentCellController(model: model))
        }
    }
    
}
