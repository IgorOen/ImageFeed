import UIKit

final class ImagesListCell: UITableViewCell {
    static let reuseIdentifier = "ImagesListCell"

    let cellImageView = UIImageView()
    let dateLabel = UILabel()
    let likeButton = UIButton(type: .custom)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        selectionStyle = .none
        backgroundColor = UIColor(named: "YP Black (iOS)")
        cellImageView.contentMode = .scaleAspectFill
        cellImageView.layer.cornerRadius = 16
        cellImageView.clipsToBounds = true
        dateLabel.font = .systemFont(ofSize: 17)
        dateLabel.textColor = UIColor(named: "YP White (iOS)")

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

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
