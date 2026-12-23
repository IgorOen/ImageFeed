import CoreGraphics
import Foundation

struct UrlsResult: Codable {
    let regular: String
    let full: String
}

struct PhotoResult: Codable {
    let id: String
    let width: Int
    let height: Int
    let createdAt: String?
    let description: String?
    let urls: UrlsResult
    let likedByUser: Bool

    private enum CodingKeys: String, CodingKey {
        case id
        case width
        case height
        case createdAt = "created_at"
        case description
        case urls
        case likedByUser = "liked_by_user"
    }
}

struct Photo {
    let id: String
    let size: CGSize
    let createdAt: Date?
    let welcomeDescription: String?
    let thumbImageURL: String
    let largeImageURL: String
    let isLiked: Bool
}

final class ImagesListService {
    static let shared = ImagesListService()

    static let didChangeNotification = Notification.Name(
        rawValue: "ImagesListServiceDidChange"
    )

    private(set) var photos: [Photo] = []
    private var lastLoadedPage: Int?
    private var task: URLSessionTask?
    private let urlSession = URLSession.shared
    private let dateFormatter = ISO8601DateFormatter()

    func fetchPhotosNextPage() {
        guard task == nil else { return }

        let nextPage = (lastLoadedPage ?? 0) + 1

        guard let token = OAuth2TokenStorage.shared.token else {
            print(
                "[ImagesListService.fetchPhotosNextPage]: NetworkError - отсутствует токен авторизации, page: \(nextPage)"
            )
            return
        }

        guard
            let request = makePhotosRequest(
                page: nextPage,
                token: token
            )
        else {
            print(
                "[ImagesListService.fetchPhotosNextPage]: NetworkError - некорректный запрос, page: \(nextPage)"
            )
            return
        }

        let task = urlSession.objectTask(for: request) {
            [weak self] (result: Result<[PhotoResult], Error>) in
            guard let self else { return }

            self.task = nil

            switch result {
            case .success(let results):
                let newPhotos = results.map { result in
                    Photo(
                        id: result.id,
                        size: CGSize(
                            width: result.width,
                            height: result.height
                        ),
                        createdAt: result.createdAt.flatMap {
                            self.dateFormatter.date(from: $0)
                        },
                        welcomeDescription: result.description,
                        thumbImageURL: result.urls.regular,
                        largeImageURL: result.urls.full,
                        isLiked: result.likedByUser
                    )
                }

                self.photos.append(contentsOf: newPhotos)
                self.lastLoadedPage = nextPage

                NotificationCenter.default.post(
                    name: ImagesListService.didChangeNotification,
                    object: self
                )

            case .failure(let error):
                print(
                    "[ImagesListService.fetchPhotosNextPage]: \(type(of: error)) - \(error), page: \(nextPage)"
                )
            }
        }

        self.task = task
        task.resume()
    }

    func changeLike(
        photoId: String,
        isLike: Bool,
        _ completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard let token = OAuth2TokenStorage.shared.token else {
            print(
                "[ImagesListService.changeLike]: NetworkError - отсутствует токен авторизации, photoId: \(photoId), isLike: \(isLike)"
            )
            completion(.failure(NetworkError.invalidRequest))
            return
        }

        guard
            let url = URL(
                string:
                    "\(Constants.defaultBaseURLString)/photos/\(photoId)/like"
            )
        else {
            print(
                "[ImagesListService.changeLike]: NetworkError - некорректный URL, photoId: \(photoId), isLike: \(isLike)"
            )
            completion(.failure(NetworkError.invalidRequest))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = isLike ? "POST" : "DELETE"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let task = urlSession.data(for: request) { [weak self] result in
            guard let self else { return }

            switch result {
            case .success:
                // Поиск индекса элемента
                if let index = self.photos.firstIndex(where: {
                    $0.id == photoId
                }) {
                    // Текущий элемент
                    let photo = self.photos[index]
                    // Копия элемента с инвертированным значением isLiked.
                    let newPhoto = Photo(
                        id: photo.id,
                        size: photo.size,
                        createdAt: photo.createdAt,
                        welcomeDescription: photo.welcomeDescription,
                        thumbImageURL: photo.thumbImageURL,
                        largeImageURL: photo.largeImageURL,
                        isLiked: !photo.isLiked
                    )
                    // Заменяем элемент в массиве.
                    self.photos = self.photos.withReplaced(
                        itemAt: index,
                        newValue: newPhoto
                    )
                }

                completion(.success(()))

            case .failure(let error):
                print(
                    "[ImagesListService.changeLike]: \(type(of: error)) - \(error), photoId: \(photoId), isLike: \(isLike)"
                )
                completion(.failure(error))
            }
        }

        task.resume()
    }

    func clean() {
        task?.cancel()
        task = nil
        photos = []
        lastLoadedPage = nil
    }
    
    private func makePhotosRequest(page: Int, token: String) -> URLRequest? {
        guard
            var urlComponents = URLComponents(
                string: "\(Constants.defaultBaseURLString)/photos"
            )
        else {
            return nil
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "per_page", value: "10"),
        ]

        guard let url = urlComponents.url else {
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return request
    }
}

extension Array {
    func withReplaced(itemAt index: Int, newValue: Element) -> [Element] {
        var copy = self
        copy[index] = newValue
        return copy
    }
}
