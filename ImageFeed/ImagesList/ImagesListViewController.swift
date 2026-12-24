import Kingfisher
import UIKit

protocol ImagesListViewControllerProtocol: AnyObject {
    var presenter: ImagesListPresenterProtocol? { get set }

    func updateTableViewAnimated(photos: [Photo])
    func showProgress()
    func dismissProgress()
    func updateLike(photoId: String)
    func showLikeErrorAlert()
}

final class ImagesListViewController: UIViewController,
    ImagesListViewControllerProtocol
{
    var presenter: ImagesListPresenterProtocol?

    private let tableView = UITableView()
    private var imagesListServiceObserver: NSObjectProtocol?
    private var photos: [Photo] = []
    private var loadedPhotoIDs: Set<String> = []

    private lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.backgroundColor = UIColor(resource: .ypBlackIOS)
        tableView.separatorStyle = .none
        tableView.rowHeight = 200
        tableView.contentInset = UIEdgeInsets(
            top: 12,
            left: 0,
            bottom: 12,
            right: 0
        )

        tableView.register(
            ImagesListCell.self,
            forCellReuseIdentifier: ImagesListCell.reuseIdentifier
        )

        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])

        imagesListServiceObserver = NotificationCenter.default
            .addObserver(
                forName: ImagesListService.didChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard let self else { return }
                self.presenter?.didUpdatePhotos()
            }

        presenter?.viewDidLoad()
    }

    func updateTableViewAnimated(photos: [Photo]) {
        let oldCount = self.photos.count
        let newCount = photos.count
        self.photos = photos

        if oldCount != newCount {
            tableView.performBatchUpdates {
                let indexPaths = (oldCount..<newCount).map { i in
                    IndexPath(row: i, section: 0)
                }
                tableView.insertRows(at: indexPaths, with: .automatic)
            } completion: { _ in
            }
        }
    }

    func showLikeErrorAlert() {
        let alertController = UIAlertController(
            title: "Что-то пошло не так",
            message: "Не удалось изменить состояние лайка. Попробуйте ещё раз",
            preferredStyle: .alert
        )

        let okAction = UIAlertAction(
            title: "Ок",
            style: .default,
            handler: nil
        )

        alertController.addAction(okAction)
        present(alertController, animated: true, completion: nil)
    }
}

extension ImagesListViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        photos.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ImagesListCell.reuseIdentifier,
            for: indexPath
        )

        guard let imageListCell = cell as? ImagesListCell else {
            return UITableViewCell()
        }

        imageListCell.delegate = self
        configCell(for: imageListCell, with: indexPath)
        return imageListCell
    }
}

extension ImagesListViewController {
    func configCell(for cell: ImagesListCell, with indexPath: IndexPath) {
        let photo = photos[indexPath.row]

        guard let url = URL(string: photo.thumbImageURL) else {
            return
        }

        cell.cellImageView.kf.indicatorType = .activity

        cell.cellImageView.kf.setImage(
            with: url,
            placeholder: UIImage(resource: .placeholder)
        ) { [weak self] result in
            guard let self else { return }

            switch result {
            case .success:
                guard !self.loadedPhotoIDs.contains(photo.id) else {
                    return
                }

                self.loadedPhotoIDs.insert(photo.id)

                self.tableView.reloadRows(
                    at: [indexPath],
                    with: .automatic
                )

            case .failure(let error):
                print(
                    "[configCell]: \(type(of: error)) - \(error.localizedDescription)"
                )
            }
        }

        if let createdAt = photo.createdAt {
            cell.dateLabel.text = dateFormatter.string(from: createdAt)
        } else {
            cell.dateLabel.text = nil
        }

        cell.setIsLiked(photo.isLiked)
    }
}

extension ImagesListViewController: UITableViewDelegate {
    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let photo = photos[indexPath.row]

        guard let fullImageURL = URL(string: photo.largeImageURL) else {
            return
        }

        let viewController = SingleImageViewController()
        viewController.fullImageURL = fullImageURL
        viewController.modalPresentationStyle = .fullScreen
        present(viewController, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        heightForRowAt indexPath: IndexPath
    ) -> CGFloat {
        let photo = photos[indexPath.row]

        guard loadedPhotoIDs.contains(photo.id) else {
            return 200
        }

        let imageInsets = UIEdgeInsets(top: 4, left: 16, bottom: 4, right: 16)
        let imageViewWidth =
            tableView.bounds.width - imageInsets.left - imageInsets.right
        let imageWidth = photo.size.width
        let scale = imageViewWidth / imageWidth
        let cellHeight =
            photo.size.height * scale + imageInsets.top + imageInsets.bottom

        return cellHeight
    }

    func tableView(
        _ tableView: UITableView,
        willDisplay cell: UITableViewCell,
        forRowAt indexPath: IndexPath
    ) {
        presenter?.willDisplayRow(
            indexPath.row,
            photosCount: photos.count
        )
    }
}

extension ImagesListViewController: ImagesListCellDelegate {
    func imageListCellDidTapLike(_ cell: ImagesListCell) {
        guard let indexPath = tableView.indexPath(for: cell) else { return }

        presenter?.didTapLike(photos[indexPath.row])
    }

    func showProgress() {
        UIBlockingProgressHUD.show()
    }

    func dismissProgress() {
        UIBlockingProgressHUD.dismiss()
    }

    func updateLike(photoId: String) {
        guard let row = photos.firstIndex(where: { $0.id == photoId }) else {
            return
        }

        let indexPath = IndexPath(row: row, section: 0)
        let cell = tableView.cellForRow(at: indexPath) as? ImagesListCell

        cell?.setIsLiked(photos[row].isLiked)
    }
}
