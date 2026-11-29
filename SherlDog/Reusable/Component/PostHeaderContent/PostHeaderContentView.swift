//
//  PostHeaderContentView.swift
//  SherlDog
//
//  Created by 최규현 on 5/25/26.
//

import UIKit
import FirebaseFirestore
import Kingfisher
import RxCocoa

struct PostHeaderModel {
    let profileImage: String
    let name: String
    let petProfile: [PetProfile]
    let postDate: Timestamp
}

final class PostHeaderContentView: UIView {
    private let profileImageView = UIImageView()
    private let nameLabel = UILabel()
    private let dateLabel = UILabel()
    private let infoLabel = UILabel()
    private let petProfilesView = OverlappingPetProfilesView(diameter: 24,
                                                             overlap: 12)
    private let nameConfigStack = UIStackView()
    private let infoStackView = UIStackView()
    private let nameInfoStackView = UIStackView()
    private let horizontalStackView = UIStackView()
    let configButton = UIButton()
    private let tap = UITapGestureRecognizer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        configureUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func prepareForReuse() {
        profileImageView.kf.cancelDownloadTask()
        profileImageView.image = nil
        nameLabel.text = nil
        infoLabel.text = nil
        petProfilesView.clear()
    }

    func configure(data: PostHeaderModel) {
        nameLabel.text = data.name
//        infoLabel.text = [petProfilesToNames(data.petProfile), timestampToDate(data.postDate)]
//            .filter { !$0.isEmpty }.joined(separator: SDLiteral.CommunityView.separateDot)
        infoLabel.text = petProfilesToNames(data.petProfile)
        dateLabel.text = SDLiteral.CommunityView.separateDot + timestampToDate(data.postDate)

        let size = CGSize(width: 32, height: 32)
        let processor = DownsamplingImageProcessor(size: size)
        profileImageView.kf.indicatorType = .activity
        KF.url(URL(string: data.profileImage))
            .placeholder(UIImage.petAvatar)
            .setProcessor(processor)
            .cacheOriginalImage()
            .fade(duration: 0.25)
            .onFailureImage(UIImage.petAvatar)
            .set(to: profileImageView)
        
        petProfilesView.setProfiles(data.petProfile)
    }

    func settingMenu(menu: UIMenu) {
        configButton.menu = menu
    }
}

// MARK: - Data mapping helpers
extension PostHeaderContentView {
    private func timestampToDate(_ time: Timestamp) -> String {
        let date = time.dateValue()
        let formatter = DateFormatter.todayStyle(date)

        return formatter.string(from: date)
    }

    private func petProfilesToNames(_ data: [PetProfile]) -> String {
        return data.map(\.name).joined(separator: " ")
    }
}

private extension PostHeaderContentView {
    func setupUI() {
        nameConfigStack.axis = .horizontal
        nameConfigStack.alignment = .center
        nameConfigStack.distribution = .equalSpacing
        
        infoStackView.axis = .horizontal
        infoStackView.alignment = .center
        infoStackView.spacing = 3
        
        nameInfoStackView.axis = .vertical
        nameInfoStackView.alignment = .fill
        nameInfoStackView.spacing = 0

        horizontalStackView.axis = .horizontal
        horizontalStackView.alignment = .center
        horizontalStackView.spacing = 8
        
        [petProfilesView, infoLabel, dateLabel].forEach { infoStackView.addArrangedSubview($0) }
        [nameLabel, configButton].forEach { nameConfigStack.addArrangedSubview($0) }
        [nameConfigStack, infoStackView].forEach { nameInfoStackView.addArrangedSubview($0) }
        [profileImageView, nameInfoStackView].forEach { horizontalStackView.addArrangedSubview($0) }

        addSubviews([
            horizontalStackView
        ])

        horizontalStackView.addGestureRecognizer(tap)

        // 스타일
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.layer.cornerRadius = 8
        profileImageView.clipsToBounds = true

        nameLabel.font = .body1
        nameLabel.textColor = .textPrimary
        
        infoLabel.font = .body5
        infoLabel.textColor = .gray500
        
        dateLabel.font = .body5
        dateLabel.textColor = .gray500
        
        configButton.setTitle(SDLiteral.CommunityView.dotdotdot, for: .normal)
        configButton.setTitleColor(.textPrimary, for: .normal)
        configButton.titleLabel?.font = .body1
        configButton.showsMenuAsPrimaryAction = true
    }

    func configureUI() {
        profileImageView.snp.makeConstraints {
            $0.size.equalTo(44)
        }

        horizontalStackView.snp.makeConstraints {
            $0.top.bottom.equalToSuperview()
            $0.leading.equalToSuperview()
            $0.trailing.equalToSuperview()
        }
        
        configButton.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        dateLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
//        configButton.snp.makeConstraints {
//            $0.trailing.equalToSuperview()
//            $0.centerY.equalTo(horizontalStackView)
//        }
    }
}

extension PostHeaderContentView {
    var profileTap: ControlEvent<Void> {
        return ControlEvent<Void>(
            events: tap.rx.event
                .filter { $0.state == .ended }
                .map { _ in }
        )
    }
}
