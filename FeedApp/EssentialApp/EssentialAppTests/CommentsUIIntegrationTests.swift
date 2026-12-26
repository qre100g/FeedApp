//
//  CommentsUIIntegrationTests.swift
//  EssentialApp
//
//  Created by Mukesh Kondreddy on 26/12/26.
//

import XCTest
import Combine
import EssentialFeed
import EssentialFeediOS
import EssentialApp

final class CommentsUIIntegrationTests: XCTestCase {
    
    func test_commentsView_hasTitle() {
        let (sut, _) = makeSUT()
        
        sut.loadViewIfNeeded()

        XCTAssertEqual(sut.title, commentsViewTitle)
    }

    func test_loadCommentsActions_requestCommentsFromLoader() {
        let (sut, loader) = makeSUT()
        XCTAssertEqual(loader.loadCommentsCallCount, 0, "Expected no loading requests before view is loaded")
        
        sut.simulateViewAppearance()
        XCTAssertEqual(loader.loadCommentsCallCount, 1, "Expected a loading request on view appearing")
        
        sut.simulateUserInitiatedReload()
        XCTAssertEqual(loader.loadCommentsCallCount, 2, "Expected another loading request after user initiated reload")
        
        sut.simulateUserInitiatedReload()
        XCTAssertEqual(loader.loadCommentsCallCount, 3, "Expected yet another loading request after user initiated reload")

        sut.simulateViewAppearance()
        XCTAssertEqual(loader.loadCommentsCallCount, 3, "Expected no loading request after view reappeared")
    }
    
    func test_loadingCommentsIndicator_isVisibleWhileLoadingComments() {
        let (sut, loader) = makeSUT()

        sut.simulateViewAppearance()
        XCTAssertTrue(sut.isShowingLoadingIndicator, "Expected loading indicator once the view is appeared")
        
        loader.completeCommentLoading(at: 0)
        XCTAssertFalse(sut.isShowingLoadingIndicator, "Expected no loading indicator after comment loaded")
        
        sut.simulateUserInitiatedReload()
        XCTAssertTrue(sut.isShowingLoadingIndicator, "Expected loading indicator once the user initiated reload")
        
        loader.completeCommentLoadingWithError(at: 1)
        XCTAssertFalse(sut.isShowingLoadingIndicator, "Expected no loading indicator once the user initiated loading is completed")
    }
    
    func test_loadFeedCompletion_rendersSuccessfullyLoadedFeed() {
        let comment0 = makeComment(username: "a username", message: "a message", date: Date())
        let comment1 = makeComment(username: "another username", message: "another message", date: Date())
        let (sut, loader) = makeSUT()

        sut.simulateViewAppearance()
        assertThat(sut, isRendering: [])
        
        loader.completeCommentLoading(with: [comment0], at: 0)
        assertThat(sut, isRendering: [comment0])
        
        sut.simulateUserInitiatedReload()
        loader.completeCommentLoading(with: [comment0, comment1], at: 1)
        assertThat(sut, isRendering: [comment0, comment1])
    }
    
    func test_loadFeedCompletion_rendersSuccessfullyLoadedEmptyFeedAfterNonEmptyFeed() {
        let comment0 = makeComment(username: "a username", message: "a message", date: Date())
        let comment1 = makeComment(username: "another username", message: "another message", date: Date())
        let (sut, loader) = makeSUT()
        
        sut.simulateViewAppearance()
        loader.completeCommentLoading(with: [comment0, comment1], at: 0)
        assertThat(sut, isRendering: [comment0, comment1])
        
        sut.simulateUserInitiatedReload()
        loader.completeCommentLoading(with: [], at: 1)
        assertThat(sut, isRendering: [])
    }
    
    func test_loadFeedCompletion_doesNotAlterCurrentRenderingStateOnLoadError() {
        let comment = makeComment(username: "a username", message: "a message", date: Date())
        let (sut, loader) = makeSUT()

        sut.simulateViewAppearance()
        assertThat(sut, isRendering: [])
        
        loader.completeCommentLoading(with: [comment], at: 0)
        assertThat(sut, isRendering: [comment])
        
        sut.simulateUserInitiatedReload()
        loader.completeCommentLoadingWithError(at: 1)
        assertThat(sut, isRendering: [comment])
    }
    
    func test_loadCommentCompletion_rendersErrorMessageOnErrorUntilNextReload() {
        let (sut, loader) = makeSUT()
        
        sut.simulateViewAppearance()
        XCTAssertEqual(sut.errorMessage, nil)
        
        loader.completeCommentLoadingWithError()
        XCTAssertEqual(sut.errorMessage, loadError)
        
        sut.simulateUserInitiatedReload()
        XCTAssertEqual(sut.errorMessage, nil)
    }
    
    func test_tapOnErrorView_hidesErrorMessage() {
        let (sut, loader) = makeSUT()
        
        sut.simulateViewAppearance()
        XCTAssertEqual(sut.errorMessage, nil)
        
        loader.completeCommentLoadingWithError(at: 0)
        XCTAssertEqual(sut.errorMessage, loadError)
        
        sut.simulateErrorViewTap()
        XCTAssertEqual(sut.errorMessage, nil)
    }
    
    func test_loadCommentCompletion_dispatchesFromBackgroundToMainThread() {
        let (sut, loader) = makeSUT()
        sut.simulateViewAppearance()
        
        let exp = expectation(description: "Wait for background queue")
        DispatchQueue.global().async {
            loader.completeCommentLoading()
            exp.fulfill()
        }
        
        wait(for: [exp], timeout: 1.0)
    }
    
    func test_onSUTDeallocation_cancelsRequest() {
        var sut: ListViewController?
        var cancelledRequests: Int = 0
        
        autoreleasepool {
            sut = CommentsUIComposer.commentsComposedWith {
                PassthroughSubject<[ImageComment], Error>()
                    .handleEvents(receiveCancel: { cancelledRequests += 1 })
                    .eraseToAnyPublisher()
            }
            sut?.simulateViewAppearance()
        }
        
        XCTAssertEqual(cancelledRequests, 0, "Expected cancelled requests is 0 got instead \(cancelledRequests)")
        
        sut = nil
        
        XCTAssertEqual(cancelledRequests, 1, "Expected cancelled requests is 1 got instead \(cancelledRequests)")
    }
    
    // MARK: - Helpers
    
    private func makeSUT(
        file: StaticString = #filePath,
        line: UInt = #line
    ) -> (sut: ListViewController, loader: CommentsLoaderSpy) {
        let loader = CommentsLoaderSpy()
        let sut = CommentsUIComposer.commentsComposedWith(commentsLoader: loader.loadPublisher)
        trackMemoryLeaks(loader, file: file, line: line)
        trackMemoryLeaks(sut, file: file, line: line)
        return (sut, loader)
    }
    
    private func makeComment(
        username: String,
        message: String,
        date: Date
    ) -> ImageComment {
        ImageComment(id: UUID(), message: message, createdAt: date, username: username)
    }

}

extension CommentsUIIntegrationTests {
    
    class CommentsLoaderSpy {
        
        private(set) var commentRequests = [PassthroughSubject<[ImageComment], Error>]()
        
        var loadCommentsCallCount: Int {
            commentRequests.count
        }
        
        func loadPublisher() -> AnyPublisher<[ImageComment], Error> {
            let publisher = PassthroughSubject<[ImageComment], Error>()
            commentRequests.append(publisher)
            return publisher.eraseToAnyPublisher()
        }
        
        func completeCommentLoading(with images: [ImageComment] = [], at index: Int = 0) {
            commentRequests[index].send(images)
        }
        
        func completeCommentLoadingWithError(at index: Int = 0) {
            let error = NSError(domain: "any-domain", code: 0)
            commentRequests[index].send(completion: .failure(error))
        }
    }
}

extension CommentsUIIntegrationTests {
    
    func assertThat(
        _ sut: ListViewController,
        isRendering comments: [ImageComment],
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        sut.tableView.enforceLayoutCycle()
        
        guard sut.numberOfRenderedViews() == comments.count else {
            XCTFail("Expected \(comments.count) comments, got \(sut.numberOfRenderedViews()) instead", file: file, line: line)
            return
        }
        
        ImageCommentsPresenter.map(comments).comments.enumerated().forEach { index, comment in
            assertThat(sut, hasViewConfiguredFor: comment, at: index, file: file, line: line)
        }
        
        executeRunLoopToCleanUpReferences()
    }
    
    func assertThat(
        _ sut: ListViewController,
        hasViewConfiguredFor comment: ImageCommentViewModel,
        at index: Int,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let view = sut.commentView(at: index)
        
        guard let cell = view as? ImageCommentCell else {
            XCTFail("Expected \(ImageCommentCell.self) instance, got \(String(describing: view)) instead", file: file, line: line)
            return
        }
        
        XCTAssertEqual(cell.username, comment.username, file: file, line: line)
        XCTAssertEqual(cell.date, comment.date, file: file, line: line)
        XCTAssertEqual(cell.message, comment.message, file: file, line: line)
    }
    
    private func executeRunLoopToCleanUpReferences() {
        RunLoop.current.run(until: Date())
    }
    
}
