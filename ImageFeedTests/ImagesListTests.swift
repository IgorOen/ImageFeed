@testable import ImageFeed
import XCTest

final class ImagesListTests: XCTestCase {
    @MainActor
    func testViewControllerLoadsFirstPage() {
        let service = ImagesListServiceSpy()
        let presenter = ImagesListPresenter(imagesListService: service)
        let viewController = ImagesListViewController()

        viewController.presenter = presenter
        presenter.view = viewController

        _ = viewController.view

        XCTAssertEqual(service.fetchCount, 1)
    }

    @MainActor
    func testLastRowRequestsNextPage() {
        let service = ImagesListServiceSpy()
        let presenter = ImagesListPresenter(imagesListService: service)

        presenter.willDisplayRow(9, photosCount: 10)

        XCTAssertEqual(service.fetchCount, 1)
    }

    @MainActor
    func testOtherRowDoesNotRequestNextPage() {
        let service = ImagesListServiceSpy()
        let presenter = ImagesListPresenter(imagesListService: service)

        presenter.willDisplayRow(8, photosCount: 10)

        XCTAssertEqual(service.fetchCount, 0)
    }

    @MainActor
    func testLikeUpdatesPhoto() {
        let service = ImagesListServiceSpy()
        let presenter = ImagesListPresenter(imagesListService: service)
        let view = ImagesListViewControllerSpy()

        presenter.view = view

        let photo = makePhoto(isLiked: false)
        service.photos = [makePhoto(isLiked: true)]

        presenter.didTapLike(photo)

        XCTAssertEqual(service.photoId, photo.id)
        XCTAssertEqual(service.isLike, true)
        XCTAssertEqual(view.photos.first?.isLiked, true)
        XCTAssertEqual(view.updatedPhotoId, photo.id)
        XCTAssertTrue(view.progressShown)
        XCTAssertTrue(view.progressDismissed)
        XCTAssertFalse(view.errorShown)
    }

    @MainActor
    func testLikedPhotoRequestsUnlike() {
        let service = ImagesListServiceSpy()
        let presenter = ImagesListPresenter(imagesListService: service)
        let photo = makePhoto(isLiked: true)

        presenter.didTapLike(photo)

        XCTAssertEqual(service.photoId, photo.id)
        XCTAssertEqual(service.isLike, false)
    }

    @MainActor
    func testLikeFailureShowsError() {
        let service = ImagesListServiceSpy()
        service.result = .failure(URLError(.notConnectedToInternet))

        let presenter = ImagesListPresenter(imagesListService: service)
        let view = ImagesListViewControllerSpy()

        presenter.view = view

        presenter.didTapLike(makePhoto(isLiked: false))

        XCTAssertTrue(view.errorShown)
        XCTAssertTrue(view.progressDismissed)
        XCTAssertNil(view.updatedPhotoId)
    }

    @MainActor
    private func makePhoto(isLiked: Bool) -> Photo {
        Photo(
            id: "test-photo",
            size: CGSize(width: 100, height: 100),
            createdAt: nil,
            welcomeDescription: nil,
            thumbImageURL: "",
            largeImageURL: "",
            isLiked: isLiked
        )
    }
}

@MainActor
private final class ImagesListServiceSpy: ImagesListServiceProtocol {
    var photos: [Photo] = []
    var fetchCount = 0
    var photoId: String?
    var isLike: Bool?
    var result: Result<Void, Error> = .success(())

    func fetchPhotosNextPage() {
        fetchCount += 1
    }

    func changeLike(
        photoId: String,
        isLike: Bool,
        _ completion: @escaping (Result<Void, Error>) -> Void
    ) {
        self.photoId = photoId
        self.isLike = isLike
        completion(result)
    }
}

@MainActor
private final class ImagesListViewControllerSpy:
    ImagesListViewControllerProtocol
{
    var presenter: ImagesListPresenterProtocol?

    var photos: [Photo] = []
    var updatedPhotoId: String?
    var progressShown = false
    var progressDismissed = false
    var errorShown = false

    func updateTableViewAnimated(photos: [Photo]) {
        self.photos = photos
    }

    func showProgress() {
        progressShown = true
    }

    func dismissProgress() {
        progressDismissed = true
    }

    func updateLike(photoId: String) {
        updatedPhotoId = photoId
    }

    func showLikeErrorAlert() {
        errorShown = true
    }
}
