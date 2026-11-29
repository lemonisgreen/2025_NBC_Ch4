import UIKit
import SnapKit
import Kingfisher

final class OverlappingPetProfilesView: UIStackView {
    enum ImageSource {
        case remote(URL?)
        case local(UIImage?)
    }

    private let diameter: CGFloat
    private let avatarContentMode: UIView.ContentMode
    private let borderColor: UIColor
    private let placeholder: UIImage?
    private let failureImage: UIImage?
    private let processor: DownsamplingImageProcessor

    init(
        diameter: CGFloat = 36,
        overlap: CGFloat = 18,
        contentMode: UIView.ContentMode = .scaleAspectFill,
        borderColor: UIColor = .white,
        placeholder: UIImage? = .petAvatar,
        failureImage: UIImage? = .petAvatar,
        downsamplingSize: CGSize? = nil
    ) {
        self.diameter = diameter
        self.avatarContentMode = contentMode
        self.borderColor = borderColor
        self.placeholder = placeholder
        self.failureImage = failureImage
        processor = DownsamplingImageProcessor(
            size: downsamplingSize ?? CGSize(width: diameter, height: diameter)
        )

        super.init(frame: .zero)

        axis = .horizontal
        alignment = .center
        spacing = -overlap
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setProfiles(_ profiles: [PetProfile]) {
        setImages(profiles.map { .remote(URL(string: $0.image)) })
    }

    func setImages(_ sources: [ImageSource]) {
        clear()

        for source in sources {
            let imageView = UIImageView()
            imageView.contentMode = avatarContentMode
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = diameter / 2

            imageView.layer.borderColor = borderColor.cgColor
            imageView.layer.borderWidth = 1

            addArrangedSubview(imageView)
            imageView.snp.makeConstraints { $0.size.equalTo(diameter) }

            switch source {
            case .local(let image):
                imageView.image = image
            case .remote(let url):
                imageView.kf.indicatorType = .activity
                KF.url(url)
                    .placeholder(placeholder)
                    .setProcessor(processor)
                    .cacheOriginalImage()
                    .fade(duration: 0.25)
                    .onFailureImage(failureImage)
                    .set(to: imageView)
            }
        }
    }

    func clear() {
        for case let imageView as UIImageView in arrangedSubviews {
            imageView.kf.cancelDownloadTask()
            imageView.removeFromSuperview()
        }
    }
}
