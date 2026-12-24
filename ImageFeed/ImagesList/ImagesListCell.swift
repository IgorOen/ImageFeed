import Kingfisher
import UIKit

protocol ImagesListCellDelegate: AnyObject {
    func imageListCellDidTapLike(_ cell: ImagesListCell)
}

final class ImagesListCell: UITableViewCell {
    static let reuseIdentifier = "ImagesListCell"

    let cellImageView = UIImageView()
    let dateLabel = UILabel()
    let likeButton = UIButton(type: .custom)
    weak var delegate: ImagesListCellDelegate?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        selectionStyle = .none
        backgroundColor = UIColor(resource: .ypBlackIOS)
        cellImageView.contentMode = .scaleAspectFill
        cellImageView.layer.cornerRadius = 16
        cellImageView.clipsToBounds = true
        dateLabel.font = .systemFont(ofSize: 17)
        dateLabel.textColor = UIColor(resource: .ypWhiteIOS)
        likeButton.addTarget(
            self,
            action: #selector(likeButtonClicked),
            for: .touchUpInside
        )

        for subview in [cellImageView, dateLabel, likeButton] {
            subview.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(subview)
        }

        NSLayoutConstraint.activate([
            cellImageView.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 4
            ),
            cellImageView.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -4
            ),
            cellImageView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: 16
            ),
            cellImageView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -16
            ),

            dateLabel.leadingAnchor.constraint(
                equalTo: cellImageView.leadingAnchor,
                constant: 8
            ),
            dateLabel.bottomAnchor.constraint(
                equalTo: cellImageView.bottomAnchor,
                constant: -8
            ),
            dateLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: cellImageView.trailingAnchor,
                constant: -8
            ),

            likeButton.topAnchor.constraint(equalTo: cellImageView.topAnchor),
            likeButton.trailingAnchor.constraint(
                equalTo: cellImageView.trailingAnchor
            ),
            likeButton.widthAnchor.constraint(equalToConstant: 44),
            likeButton.heightAnchor.constraint(equalToConstant: 44),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()

        // Отменяем загрузку, чтобы избежать багов при переиспользовании ячеек
        cellImageView.kf.cancelDownloadTask()
    }

    @IBAction private func likeButtonClicked() {
        delegate?.imageListCellDidTapLike(self)
    }

    func setIsLiked(_ isLiked: Bool) {
        let likeImage = UIImage(resource: isLiked ? .likeButtonOn : .likeButtonOff)
        likeButton.setImage(likeImage, for: .normal)
        likeButton.accessibilityIdentifier = isLiked
            ? "like button on"
            : "like button off"
    }
}
