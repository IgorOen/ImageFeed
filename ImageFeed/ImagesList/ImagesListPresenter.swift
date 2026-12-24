import Foundation

protocol ImagesListServiceProtocol {
    var photos: [Photo] { get }

    func fetchPhotosNextPage()

    func changeLike(
        photoId: String,
        isLike: Bool,
        _ completion: @escaping (Result<Void, Error>) -> Void
    )
}

extension ImagesListService: ImagesListServiceProtocol {}

protocol ImagesListPresenterProtocol {
    var view: ImagesListViewControllerProtocol? { get set }

    func viewDidLoad()
    func didUpdatePhotos()
    func willDisplayRow(_ row: Int, photosCount: Int)
    func didTapLike(_ photo: Photo)
}

final class ImagesListPresenter: ImagesListPresenterProtocol {
    weak var view: ImagesListViewControllerProtocol?

    private let imagesListService: ImagesListServiceProtocol

    init(
        imagesListService: ImagesListServiceProtocol = ImagesListService.shared
    ) {
        self.imagesListService = imagesListService
    }

    func viewDidLoad() {
        imagesListService.fetchPhotosNextPage()
    }

    func didUpdatePhotos() {
        view?.updateTableViewAnimated(photos: imagesListService.photos)
    }

    func willDisplayRow(_ row: Int, photosCount: Int) {
        if row == photosCount - 1 {
            imagesListService.fetchPhotosNextPage()
        }
    }

    func didTapLike(_ photo: Photo) {
        view?.showProgress()

        imagesListService.changeLike(
            photoId: photo.id,
            isLike: !photo.isLiked
        ) { [weak self] result in
            guard let self else { return }

            self.view?.dismissProgress()

            switch result {
            case .success:
                self.didUpdatePhotos()
                self.view?.updateLike(photoId: photo.id)
            case .failure:
                self.view?.showLikeErrorAlert()
            }
        }
    }
}
