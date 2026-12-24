import UIKit

final class TabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()

        overrideUserInterfaceStyle = .dark
        tabBar.tintColor = UIColor(resource: .ypWhiteIOS)

        let imagesListViewController = ImagesListViewController()
        let imagesListPresenter = ImagesListPresenter()

        imagesListViewController.presenter = imagesListPresenter
        imagesListPresenter.view = imagesListViewController

        imagesListViewController.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(resource: .tabEditorialActive),
            selectedImage: nil
        )

        let profileViewController = ProfileViewController()
        let profilePresenter = ProfilePresenter()

        profileViewController.presenter = profilePresenter
        profilePresenter.view = profileViewController

        profileViewController.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(resource: .tabProfileActive),
            selectedImage: nil
        )

        self.viewControllers = [
            imagesListViewController, profileViewController,
        ]
    }
}
