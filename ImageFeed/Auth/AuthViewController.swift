import UIKit

protocol AuthViewControllerDelegate: AnyObject {
    func didAuthenticate(_ vc: AuthViewController)
}

final class AuthViewController: UIViewController {
    private let oauth2Service = OAuth2Service.shared
    private let loginButtonTitle = "Войти"

    weak var delegate: AuthViewControllerDelegate?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLayout()
    }

    private func setupLayout() {
        view.backgroundColor = UIColor(resource: .ypBlackIOS)

        let logo = UIImageView(image: UIImage(resource: .authScreenLogo))
        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(logo)

        let loginButton = UIButton(type: .system)
        loginButton.accessibilityIdentifier = "Authenticate"
        loginButton.setTitle(loginButtonTitle, for: .normal)
        loginButton.setTitleColor(
            UIColor(resource: .ypBlackIOS),
            for: .normal
        )
        loginButton.titleLabel?.font = .boldSystemFont(ofSize: 17)
        loginButton.backgroundColor = UIColor(resource: .ypWhiteIOS)
        loginButton.layer.cornerRadius = 16
        loginButton.addTarget(
            self,
            action: #selector(didTapLogin),
            for: .touchUpInside
        )
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loginButton)

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            logo.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            logo.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            logo.widthAnchor.constraint(equalToConstant: 60),
            logo.heightAnchor.constraint(equalToConstant: 60),
            loginButton.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: 16
            ),
            loginButton.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),
            loginButton.bottomAnchor.constraint(
                equalTo: view.bottomAnchor,
                constant: -124
            ),
            loginButton.heightAnchor.constraint(equalToConstant: 48),
        ])
    }

    @objc private func didTapLogin() {
        let webViewController = WebViewViewController()
        let authHelper = AuthHelper()
        let webViewPresenter = WebViewPresenter(authHelper: authHelper)

        webViewController.presenter = webViewPresenter
        webViewPresenter.view = webViewController
        webViewController.delegate = self

        let navigationController = UINavigationController(
            rootViewController: webViewController
        )
        navigationController.modalPresentationStyle = .fullScreen
        present(navigationController, animated: true)
    }

    private func fetchOAuthToken(
        _ code: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        oauth2Service.fetchOAuthToken(code) { result in
            completion(result)
        }
    }

    private func showAuthErrorAlert() {
        let alertController = UIAlertController(
            title: "Что-то пошло не так",
            message: "Не удалось войти в систему",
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

extension AuthViewController: WebViewViewControllerDelegate {
    func webViewViewController(
        _ vc: WebViewViewController,
        didAuthenticateWithCode code: String
    ) {
        vc.dismiss(animated: false)

        UIBlockingProgressHUD.show()

        fetchOAuthToken(code) { [weak self] result in
            UIBlockingProgressHUD.dismiss()

            guard let self else { return }

            switch result {
            case .success:
                self.delegate?.didAuthenticate(self)
            case .failure(let error):
                print(
                    "[AuthViewController]: \(type(of: error)) - \(error.localizedDescription)"
                )
                self.showAuthErrorAlert()
            }
        }
    }

    func webViewViewControllerDidCancel(_ vc: WebViewViewController) {
        vc.dismiss(animated: true)
    }
}
