@testable import ImageFeed
import XCTest

final class WebViewTests: XCTestCase {
    @MainActor
    func testViewControllerCallsViewDidLoad() {
        let viewController = WebViewViewController()
        let presenter = WebViewPresenterSpy()
        viewController.presenter = presenter
        presenter.view = viewController

        _ = viewController.view

        XCTAssertTrue(presenter.viewDidLoadCalled)
    }

    @MainActor
    func testPresenterCallsLoadRequest() {
        let viewController = WebViewViewControllerSpy()
        let authHelper = AuthHelper()
        let presenter = WebViewPresenter(authHelper: authHelper)
        viewController.presenter = presenter
        presenter.view = viewController

        presenter.viewDidLoad()

        XCTAssertTrue(viewController.loadRequestCalled)
    }

    @MainActor
    func testProgressVisibleWhenLessThenOne() {
        let authHelper = AuthHelper()
        let presenter = WebViewPresenter(authHelper: authHelper)
        let progress: Float = 0.6

        let shouldHideProgress = presenter.shouldHideProgress(for: progress)

        XCTAssertFalse(shouldHideProgress)
    }

    @MainActor
    func testProgressHiddenWhenOne() {
        let authHelper = AuthHelper()
        let presenter = WebViewPresenter(authHelper: authHelper)
        let progress: Float = 1.0

        let shouldHideProgress = presenter.shouldHideProgress(for: progress)

        XCTAssertTrue(shouldHideProgress)
    }

    @MainActor
    func testAuthHelperAuthURL() {
        let configuration = AuthConfiguration.standard
        let authHelper = AuthHelper(configuration: configuration)

        let url = authHelper.authURL()

        guard let urlString = url?.absoluteString else {
            XCTFail("Auth URL is nil")
            return
        }

        XCTAssertTrue(urlString.contains(configuration.authURLString))
        XCTAssertTrue(urlString.contains(configuration.accessKey))
        XCTAssertTrue(urlString.contains(configuration.redirectURI))
        XCTAssertTrue(urlString.contains("code"))
        XCTAssertTrue(urlString.contains(configuration.accessScope))
    }

    @MainActor
    func testCodeFromURL() {
        guard
            var urlComponents = URLComponents(
                string: "https://unsplash.com/oauth/authorize/native"
            )
        else {
            XCTFail("Invalid URL components")
            return
        }

        urlComponents.queryItems = [
            URLQueryItem(name: "code", value: "test code")
        ]

        guard let url = urlComponents.url else {
            XCTFail("URL is nil")
            return
        }

        let authHelper = AuthHelper()

        let code = authHelper.code(from: url)

        XCTAssertEqual(code, "test code")
    }
}
