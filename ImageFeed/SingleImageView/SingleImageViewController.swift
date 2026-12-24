import Kingfisher
import UIKit

final class SingleImageViewController: UIViewController {
    var fullImageURL: URL?
    
    var image: UIImage? {
        didSet {
            if isViewLoaded {
                view.setNeedsLayout()
                lastViewportSize = .zero
            }
        }
    }

    private let imageView = UIImageView()
    private let scrollView = UIScrollView()
    private let shareButton = UIButton(type: .custom)
    private var lastViewportSize: CGSize = .zero

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(resource: .ypBlackIOS)
        scrollView.delegate = self
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.minimumZoomScale = 0.1
        scrollView.maximumZoomScale = 1.25
        imageView.contentMode = .scaleAspectFill
        imageView.isAccessibilityElement = true
        scrollView.addSubview(imageView)

        let backButton = UIButton(type: .custom)
        backButton.accessibilityIdentifier = "nav back button white"
        backButton.setImage(UIImage(resource: .backward), for: .normal)
        backButton.addTarget(
            self,
            action: #selector(didTapBackButton),
            for: .touchUpInside
        )
        shareButton.setImage(UIImage(resource: .sharing), for: .normal)
        shareButton.addTarget(
            self,
            action: #selector(didTapShareButton),
            for: .touchUpInside
        )

        for subview in [scrollView, backButton, shareButton] {
            subview.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(subview)
        }

        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            backButton.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: 8
            ),
            backButton.topAnchor.constraint(
                equalTo: view.topAnchor,
                constant: 55
            ),
            backButton.widthAnchor.constraint(equalToConstant: 24),
            backButton.heightAnchor.constraint(equalToConstant: 24),

            shareButton.centerXAnchor.constraint(
                equalTo: safeArea.centerXAnchor
            ),
            shareButton.bottomAnchor.constraint(
                equalTo: safeArea.bottomAnchor,
                constant: -51
            ),
            shareButton.widthAnchor.constraint(equalToConstant: 74),
            shareButton.heightAnchor.constraint(equalToConstant: 64),
        ])
        
        loadImage()
    }
    
    private func loadImage() {
        guard let fullImageURL else { return }

        UIBlockingProgressHUD.show()

        imageView.kf.setImage(with: fullImageURL) { [weak self] result in
            UIBlockingProgressHUD.dismiss()

            guard let self = self else { return }
            switch result {
            case .success(let imageResult):
                self.image = imageResult.image
            case .failure:
                self.image = UIImage(resource: .placeholder)
                self.showError()
            }
        }
    }
    
    private func showError() {
        let alertController = UIAlertController(
            title: "Что-то пошло не так.",
            message: "Попробовать ещё раз?",
            preferredStyle: .alert
        )

        let cancelAction = UIAlertAction(
            title: "Не надо",
            style: .cancel,
            handler: nil
        )

        let retryAction = UIAlertAction(
            title: "Повторить",
            style: .default
        ) { [weak self] _ in
            self?.loadImage()
        }

        alertController.addAction(cancelAction)
        alertController.addAction(retryAction)

        present(alertController, animated: true, completion: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let size = scrollView.bounds.size
        guard size != lastViewportSize, size.width > 0, size.height > 0 else {
            return
        }
        lastViewportSize = size
        imageView.image = image
        guard let image else { return }

        scrollView.zoomScale = 1
        imageView.frame = CGRect(origin: .zero, size: image.size)
        scrollView.contentSize = image.size
        rescaleAndCenterImageInScrollView(image: image)
    }

    @objc private func didTapBackButton() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func didTapShareButton() {
        guard let image = image else { return }
        let activityViewController = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        activityViewController.overrideUserInterfaceStyle = .dark
        activityViewController.popoverPresentationController?.sourceView =
            shareButton
        activityViewController.popoverPresentationController?.sourceRect =
            shareButton.bounds
        present(activityViewController, animated: true)
    }

    private func rescaleAndCenterImageInScrollView(image: UIImage) {
        let minZoomScale = scrollView.minimumZoomScale
        let maxZoomScale = scrollView.maximumZoomScale

        let visibleRectSize = scrollView.bounds.size
        let imageSize = image.size

        let hScale = visibleRectSize.width / imageSize.width
        let vScale = visibleRectSize.height / imageSize.height
        let scale = max(hScale, vScale)

        scrollView.minimumZoomScale = min(minZoomScale, scale)
        scrollView.maximumZoomScale = max(maxZoomScale, scale)

        scrollView.setZoomScale(scale, animated: false)
        scrollView.layoutIfNeeded()
        centerImageInScrollView()

        let newContentSize = scrollView.contentSize
        let x = (newContentSize.width - visibleRectSize.width) / 2
        let y = (newContentSize.height - visibleRectSize.height) / 2

        scrollView.setContentOffset(CGPoint(x: x, y: y), animated: false)
    }

    private func centerImageInScrollView() {
        let visibleSize = scrollView.bounds.size
        let contentSize = scrollView.contentSize

        let horizontalInset = max(
            0,
            (visibleSize.width - contentSize.width) / 2
        )
        let verticalInset = max(
            0,
            (visibleSize.height - contentSize.height) / 2
        )

        scrollView.contentInset = UIEdgeInsets(
            top: verticalInset,
            left: horizontalInset,
            bottom: verticalInset,
            right: horizontalInset
        )
    }
}

extension SingleImageViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        centerImageInScrollView()
    }

}
