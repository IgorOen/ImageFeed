@testable import ImageFeed
import XCTest

final class ProfileTests: XCTestCase {
    @MainActor
    func testViewControllerCallsViewDidLoad() {
        let viewController = ProfileViewController()
        let presenter = ProfilePresenterSpy()
        viewController.presenter = presenter
        presenter.view = viewController

        _ = viewController.view

        XCTAssertTrue(presenter.viewDidLoadCalled)
    }

    @MainActor
    func testPresenterDisplaysProfile() {
        let view = ProfileViewControllerSpy()
        let presenter = ProfilePresenter()
        presenter.view = view

        let profile = Profile(
            username: "test",
            name: "Alex",
            loginName: "@test",
            bio: "Hello"
        )

        presenter.updateProfileDetails(profile: profile)

        XCTAssertEqual(view.name, "Alex")
        XCTAssertEqual(view.loginName, "@test")
        XCTAssertEqual(view.bio, "Hello")
    }

    @MainActor
    func testPresenterDisplaysPlaceholders() {
        let view = ProfileViewControllerSpy()
        let presenter = ProfilePresenter()
        presenter.view = view

        let profile = Profile(
            username: "",
            name: "",
            loginName: "",
            bio: nil
        )

        presenter.updateProfileDetails(profile: profile)

        XCTAssertEqual(view.name, "Имя не указано")
        XCTAssertEqual(view.loginName, "@неизвестный_пользователь")
        XCTAssertEqual(view.bio, "Профиль не заполнен")
    }

    @MainActor
    func testPresenterShowsLogoutAlert() {
        let view = ProfileViewControllerSpy()
        let presenter = ProfilePresenter()
        presenter.view = view

        presenter.didTapLogoutButton()

        XCTAssertTrue(view.showLogoutAlertCalled)
    }
}

@MainActor
private final class ProfilePresenterSpy: ProfilePresenterProtocol {
    weak var view: ProfileViewControllerProtocol?

    var viewDidLoadCalled = false

    func viewDidLoad() {
        viewDidLoadCalled = true
    }

    func updateAvatar() {}

    func didTapLogoutButton() {}

    func logout() {}
}

@MainActor
private final class ProfileViewControllerSpy: ProfileViewControllerProtocol {
    var presenter: ProfilePresenterProtocol?

    var name: String?
    var loginName: String?
    var bio: String?
    var showLogoutAlertCalled = false

    func updateProfileDetails(
        name: String,
        loginName: String,
        bio: String?
    ) {
        self.name = name
        self.loginName = loginName
        self.bio = bio
    }

    func updateAvatar(url: URL) {}

    func showLogoutAlert() {
        showLogoutAlertCalled = true
    }

    func switchToSplashViewController() {}
}
