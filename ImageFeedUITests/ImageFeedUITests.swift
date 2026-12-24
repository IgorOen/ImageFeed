import XCTest

class ImageFeedUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = false

        app.launch()
    }

    func testAuth() throws {
        let authButton = app.buttons["Authenticate"]
        XCTAssertTrue(authButton.waitForExistence(timeout: 5))
        authButton.tap()

        let webView = app.webViews["UnsplashWebView"]

        XCTAssertTrue(webView.waitForExistence(timeout: 5))

        let rejectCookiesButton = webView.buttons["Reject All"]

        if rejectCookiesButton.waitForExistence(timeout: 5) {
            rejectCookiesButton.tap()
        }

        let loginTextField = webView.descendants(
            matching: .textField
        ).element
        XCTAssertTrue(loginTextField.waitForExistence(timeout: 5))

        loginTextField.tap()
        loginTextField.typeText("")
        app.buttons["Next"].tap()

        let passwordTextField = webView.descendants(
            matching: .secureTextField
        ).element
        XCTAssertTrue(passwordTextField.waitForExistence(timeout: 5))

        passwordTextField.typeText("")
        app.buttons["Done"].tap()

        webView.buttons["Login"].tap()

        let tablesQuery = app.tables
        let cell = tablesQuery.children(matching: .cell).element(boundBy: 0)

        XCTAssertTrue(cell.waitForExistence(timeout: 10))
    }

    func testFeed() throws {
        let tablesQuery = app.tables

        let cell = tablesQuery.children(matching: .cell).element(boundBy: 0)
        XCTAssertTrue(cell.waitForExistence(timeout: 10))

        sleep(2)
        tablesQuery.element.swipeUp()

        sleep(2)

        guard let cellToLike = tablesQuery.cells.allElementsBoundByIndex.first(
            where: { cell in
                let button = cell.buttons["like button off"]
                return button.exists && app.frame.contains(button.frame)
            }
        ) else {
            XCTFail("Не найдена видимая кнопка лайка")
            return
        }

        let likeButtonOff = cellToLike.buttons["like button off"]
        let likeButtonOn = cellToLike.buttons["like button on"]

        XCTAssertTrue(likeButtonOff.waitForExistence(timeout: 5))
        likeButtonOff.tap()

        XCTAssertTrue(likeButtonOn.waitForExistence(timeout: 5))
        likeButtonOn.tap()

        XCTAssertTrue(likeButtonOff.waitForExistence(timeout: 5))

        sleep(2)

        cellToLike.tap()

        let image = app.scrollViews.images.element(boundBy: 0)
        XCTAssertTrue(image.waitForExistence(timeout: 10))

        image.pinch(withScale: 3, velocity: 1)
        image.pinch(withScale: 0.5, velocity: -1)

        let navBackButtonWhiteButton = app.buttons["nav back button white"]
        navBackButtonWhiteButton.tap()

        XCTAssertTrue(cellToLike.waitForExistence(timeout: 5))
    }

    func testProfile() throws {
        let profileButton = app.tabBars.buttons.element(boundBy: 1)

        XCTAssertTrue(profileButton.waitForExistence(timeout: 15))

        profileButton.tap()

        XCTAssertTrue(app.staticTexts["Name Lastname"].exists)
        XCTAssertTrue(app.staticTexts["@username"].exists)

        app.buttons["logout button"].tap()

        app.alerts["Уверены что хотите выйти?"].buttons["Да"].tap()

        XCTAssertTrue(
            app.buttons["Authenticate"].waitForExistence(timeout: 5)
        )
    }
}
