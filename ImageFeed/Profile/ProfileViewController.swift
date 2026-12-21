import UIKit
import Kingfisher

final class ProfileViewController: UIViewController {
    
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

        if let profile = ProfileService.shared.profile {
            updateProfileDetails(profile: profile)
        }

        profileImageServiceObserver = NotificationCenter.default
            .addObserver(
                forName: ProfileImageService.didChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard let self = self else { return }
                self.updateAvatar()
            }

        updateAvatar()
    }
    
    private func updateAvatar() {
        guard
            let profileImageURL = ProfileImageService.shared.avatarURL,
            let imageUrl = URL(string: profileImageURL)
        else { return }

        print("imageUrl: \(imageUrl)")

        let placeholderImage = UIImage(systemName: "person.circle.fill")?
            .withTintColor(.lightGray, renderingMode: .alwaysOriginal)
            .withConfiguration(UIImage.SymbolConfiguration(pointSize: 70, weight: .regular, scale: .large))

        let processor = RoundCornerImageProcessor(cornerRadius: 35) // Радиус для круга

        avatarImageView.kf.indicatorType = .activity

        avatarImageView.kf.setImage(
            with: imageUrl,
            placeholder: placeholderImage,
            options: [
                .processor(processor),
                .scaleFactor(UIScreen.main.scale), // Учитываем масштаб экрана
                .cacheOriginalImage, // Кэшируем оригинал
                .forceRefresh // Игнорируем кэш, чтобы обновить
            ]) { result in
                switch result {
                // Успешная загрузка
                case .success(let value):
                    // Картинка
                    print(value.image)
                    // Откуда картинка загружена:
                    // - .none — из сети.
                    // - .memory — из кэша оперативной памяти.
                    // - .disk — из дискового кэша.
                    print(value.cacheType)
                    // Информация об источнике.
                    print(value.source)
                // В случае ошибки
                case .failure(let error):
                    print(error)
                }
            }
    }

    private func updateProfileDetails(profile: Profile) {
        nameLabel.text = profile.name.isEmpty
            ? "Имя не указано"
            : profile.name
        loginLabel.text = profile.loginName.isEmpty
            ? "@неизвестный_пользователь"
            : profile.loginName
        bioLabel.text = (profile.bio?.isEmpty ?? true)
            ? "Профиль не заполнен"
            : profile.bio
    }
    
    private func configureAppearance() {
        view.backgroundColor = UIColor(
            red: 26.0 / 255.0,
            green: 27.0 / 255.0,
            blue: 34.0 / 255.0,
            alpha: 1
        )
        
        avatarImageView.image = UIImage(resource: .avatar)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 35
        avatarImageView.clipsToBounds = true
        
        nameLabel.text = "Екатерина Новикова"
        nameLabel.font = .boldSystemFont(ofSize: 23)
        nameLabel.textColor = .white
        nameLabel.numberOfLines = 0
        
        loginLabel.text = "@ekaterina_nov"
        loginLabel.font = .systemFont(ofSize: 13)
        loginLabel.textColor = .gray
        loginLabel.numberOfLines = 0
        
        bioLabel.text = "Hello, world!"
        bioLabel.font = .systemFont(ofSize: 13)
        bioLabel.textColor = .white
        bioLabel.numberOfLines = 0
        
        logoutButton.setImage(
            UIImage(resource: .exit),
            for: .normal
        )
        logoutButton.tintColor = UIColor(
            red: 245.0 / 255.0,
            green: 107.0 / 255.0,
            blue: 108.0 / 255.0,
            alpha: 1
        )
    }
    
    private func addSubviews() {
        let profileViews: [UIView] = [
            avatarImageView,
            nameLabel,
            loginLabel,
            bioLabel,
            logoutButton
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
            )
        ])
    }
    
    
}
