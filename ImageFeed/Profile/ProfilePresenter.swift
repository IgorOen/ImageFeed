import Foundation

protocol ProfilePresenterProtocol {
    var view: ProfileViewControllerProtocol? { get set }

    func viewDidLoad()
    func updateAvatar()
    func didTapLogoutButton()
    func logout()
}

final class ProfilePresenter: ProfilePresenterProtocol {
    weak var view: ProfileViewControllerProtocol?

    func viewDidLoad() {
        if let profile = ProfileService.shared.profile {
            updateProfileDetails(profile: profile)
        }

        updateAvatar()
    }

    func updateProfileDetails(profile: Profile) {
        let name = profile.name.isEmpty
            ? "Имя не указано"
            : profile.name

        let loginName = profile.loginName.isEmpty
            ? "@неизвестный_пользователь"
            : profile.loginName

        let bio = (profile.bio?.isEmpty ?? true)
            ? "Профиль не заполнен"
            : profile.bio

        view?.updateProfileDetails(
            name: name,
            loginName: loginName,
            bio: bio
        )
    }

    func updateAvatar() {
        guard
            let profileImageURL = ProfileImageService.shared.avatarURL,
            let imageUrl = URL(string: profileImageURL)
        else { return }

        view?.updateAvatar(url: imageUrl)
    }

    func didTapLogoutButton() {
        view?.showLogoutAlert()
    }

    func logout() {
        ProfileLogoutService.shared.logout()
        view?.switchToSplashViewController()
    }
}
