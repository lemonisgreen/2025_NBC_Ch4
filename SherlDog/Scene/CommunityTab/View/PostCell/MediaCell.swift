//
//  MediaCell.swift
//  SherlDog
//
//  Created by 최규현 on 8/10/25.
//

import UIKit
import SnapKit
import Kingfisher
import RxSwift
import RxCocoa

final class MediaCell: UICollectionViewCell {
    static let identifier = "MediaCell"
    
    private let imageView = UIImageView()
    private let petProfilesView = OverlappingPetProfilesView(
        placeholder: .logo,
        failureImage: UIImage(systemName: "xmark")
    )
    private let doubleTap = UITapGestureRecognizer()
    
    var disposeBag = DisposeBag()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        configureUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        imageView.image = nil
        petProfilesView.clear()
        disposeBag = DisposeBag()
    }
    
    // 외부에서 URL 문자열을 받는 형태
    func settingCell(_ urlString: String) {
        let size = imageView.bounds.size
        
        let processor = DownsamplingImageProcessor(size: size)
        imageView.kf.indicatorType = .activity
        KF.url(URL(string: urlString))
            .placeholder(UIImage.logo)
            .setProcessor(processor)
            .cacheOriginalImage()
            .fade(duration: 0.25)
            .onFailureImage(UIImage(systemName: "xmark"))
            .set(to: imageView)
    }
    
    func settingPetProfile(profile: [PetProfile]) {
        petProfilesView.setProfiles(profile)
    }
}

// MARK: - UI
extension MediaCell {
    private func setupUI() {
        contentView.addSubviews([
            imageView,
            petProfilesView
        ])
        
        addGestureRecognizer(doubleTap)
        
        doubleTap.numberOfTapsRequired = 2
        
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
    }
    
    private func configureUI() {
        imageView.snp.makeConstraints {
            $0.verticalEdges.equalToSuperview().inset(6)
            $0.horizontalEdges.equalToSuperview()
        }
        
        petProfilesView.snp.makeConstraints {
            $0.leading.top.equalToSuperview().inset(12)
        }
    }
    
    func configureForCommunityPost(
        imageURL: String,
        petProfiles: [PetProfile],
        category: CommunitySectionType
    ) {
        // 1) 이미지, 펫 프로필 세팅
        self.settingCell(imageURL)
        self.settingPetProfile(profile: petProfiles)
        
        // 2) 기본 값 (탐정메이트 등)
        imageView.layer.contentsGravity = .resizeAspectFill
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
        
        // 3) 수사일지 게시판이면 하단 Crop 적용
        if category == .invLogBoard {
            imageView.layer.contentsRect = CGRect(
                x: 0,
                y: 0.35,   // 상단 35% 잘라내기
                width: 1,
                height: 0.65
            )
        }
    }
}

extension MediaCell {
    fileprivate var MediadoubleTap: ControlEvent<UITapGestureRecognizer> {
        self.doubleTap.rx.event
    }
}

extension Reactive where Base: MediaCell {
    var mediaDoubleTap: ControlEvent<UITapGestureRecognizer> {
        base.MediadoubleTap
    }
}
