import Kingfisher
import UIKit

protocol ProfileViewControllerProtocol: AnyObject {
    var presenter: ProfilePresenterProtocol? { get set }

    func updateProfileDetails(
        name: String,
        loginName: String,
        bio: String?
    )

    func updateAvatar(url: URL)
    func showLogoutAlert()
    func switchToSplashViewController()
}

final class ProfileViewController: UIViewController,
    ProfileViewControllerProtocol
{
    var presenter: ProfilePresenterProtocol?

    private lazy var avatarImageView = UIImageView()
    private lazy var nameLabel = UILabel()
    private lazy var loginLabel = UILabel()
    private lazy var bioLabel = UILabel()
    private lazy var logoutButton = UIButton(type: .system)
    private var profileImageServiceObserver: NSObjectProtocol?

    override func viewDidLoad() {
        super.viewDidLoad()

        configureAppearance()
        addSubviews()
        setupConstraints()

        profileImageServiceObserver = NotificationCenter.default
            .addObserver(
                forName: ProfileImageService.didChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard let self else { return }
                self.presenter?.updateAvatar()
            }

        presenter?.viewDidLoad()
    }

    @objc private func didTapLogoutButton() {
        presenter?.didTapLogoutButton()
    }

    func showLogoutAlert() {
        let alertController = UIAlertController(
            title: "Уверены что хотите выйти?",
            message: "Оставайтесь!",
            preferredStyle: .alert
        )

        let yesAction = UIAlertAction(
            title: "Да",
            style: .default
        ) { [weak self] _ in
            self?.presenter?.logout()
        }

        let noAction = UIAlertAction(
            title: "Нет",
            style: .default,
            handler: nil
        )

        alertController.addAction(yesAction)
        alertController.addAction(noAction)

        present(alertController, animated: true, completion: nil)
    }

    func switchToSplashViewController() {
        view.window?.rootViewController = SplashViewController()
    }

    func updateAvatar(url: URL) {
        let placeholderImage = UIImage(systemName: "person.circle.fill")?
            .withTintColor(
                UIColor(resource: .ypGrayIOS),
                renderingMode: .alwaysOriginal
            )
            .withConfiguration(
                UIImage.SymbolConfiguration(
                    pointSize: 70,
                    weight: .regular,
                    scale: .large
                )
            )

        let processor = RoundCornerImageProcessor(cornerRadius: 35)

        avatarImageView.kf.indicatorType = .activity
        avatarImageView.kf.setImage(
            with: url,
            placeholder: placeholderImage,
            options: [
                .processor(processor),
                .scaleFactor(UIScreen.main.scale),
                .cacheOriginalImage,
                .forceRefresh,
            ]
        ) { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                print(
                    "[updateAvatar]: \(type(of: error)) - \(error.localizedDescription)"
                )
            }
        }
    }

    func updateProfileDetails(
        name: String,
        loginName: String,
        bio: String?
    ) {
        nameLabel.text = name
        loginLabel.text = loginName
        bioLabel.text = bio
    }

    private func configureAppearance() {
        view.backgroundColor = UIColor(resource: .ypBlackIOS)

        avatarImageView.image = UIImage(resource: .avatar)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 35
        avatarImageView.clipsToBounds = true

        nameLabel.text = "Екатерина Новикова"
        nameLabel.font = .boldSystemFont(ofSize: 23)
        nameLabel.textColor = UIColor(resource: .ypWhiteIOS)
        nameLabel.numberOfLines = 0

        loginLabel.text = "@ekaterina_nov"
        loginLabel.font = .systemFont(ofSize: 13)
        loginLabel.textColor = UIColor(resource: .ypGrayIOS)
        loginLabel.numberOfLines = 0

        bioLabel.text = "Hello, world!"
        bioLabel.font = .systemFont(ofSize: 13)
        bioLabel.textColor = UIColor(resource: .ypWhiteIOS)
        bioLabel.numberOfLines = 0

        logoutButton.setImage(
            UIImage(resource: .exit),
            for: .normal
        )
        
        logoutButton.accessibilityIdentifier = "logout button"

        logoutButton.addTarget(
            self,
            action: #selector(didTapLogoutButton),
            for: .touchUpInside
        )

        logoutButton.tintColor = UIColor(resource: .ypRedIOS)
    }

    private func addSubviews() {
        let profileViews: [UIView] = [
            avatarImageView,
            nameLabel,
            loginLabel,
            bioLabel,
            logoutButton,
        ]

        for profileView in profileViews {
            profileView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(profileView)
        }
    }

    private func setupConstraints() {
        let safeArea = view.safeAreaLayoutGuide

        NSLayoutConstraint.activate([
            avatarImageView.topAnchor.constraint(
                equalTo: safeArea.topAnchor,
                constant: 32
            ),
            avatarImageView.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: 16
            ),
            avatarImageView.widthAnchor.constraint(equalToConstant: 70),
            avatarImageView.heightAnchor.constraint(equalToConstant: 70),

            logoutButton.centerYAnchor.constraint(
                equalTo: avatarImageView.centerYAnchor
            ),
            logoutButton.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),
            logoutButton.widthAnchor.constraint(equalToConstant: 44),
            logoutButton.heightAnchor.constraint(equalToConstant: 44),

            nameLabel.topAnchor.constraint(
                equalTo: avatarImageView.bottomAnchor,
                constant: 8
            ),
            nameLabel.leadingAnchor.constraint(
                equalTo: avatarImageView.leadingAnchor
            ),
            nameLabel.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),

            loginLabel.topAnchor.constraint(
                equalTo: nameLabel.bottomAnchor,
                constant: 8
            ),
            loginLabel.leadingAnchor.constraint(
                equalTo: avatarImageView.leadingAnchor
            ),
            loginLabel.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),

            bioLabel.topAnchor.constraint(
                equalTo: loginLabel.bottomAnchor,
                constant: 8
            ),
            bioLabel.leadingAnchor.constraint(
                equalTo: avatarImageView.leadingAnchor
            ),
            bioLabel.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),
        ])
    }

}
