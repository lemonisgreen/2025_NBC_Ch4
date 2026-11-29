//
//  ArchiveCell.swift
//  SherlDog
//
//  Created by 최규현 on 6/25/25.
//

import UIKit
import RxSwift
import RxCocoa

class ArchiveCell: UICollectionViewCell {
    static let identifier: String = "ArchiveCell"
    
    var disposeBag = DisposeBag()
    private let tap = UITapGestureRecognizer()
    
    override var isSelected: Bool {
        didSet {
            if isSelected {
                self.selectedStateImageView.image = UIImage(systemName: "checkmark.circle")?
                    .withTintColor(.keycolorSecondary2, renderingMode: .alwaysOriginal)
            } else {
                self.selectedStateImageView.image = UIImage(systemName: "circle")?
                    .withTintColor(.gray200, renderingMode: .alwaysOriginal)
            }
        }
    }
    
    // MARK: - UI Property
    private let caseNumberLabel = UILabel()
    private let dateLabel = UILabel()
    private let symbolImageView = UIImageView()
    private let infoLabel = UILabel()
    private let selectedStateImageView = UIImageView()
    private let secretStateImageView = UIImageView()
    
    private let totalstackView = UIStackView()
    private let caseAndDateStackView = UIStackView()
    private let infoStackView = UIStackView()
    private let petProfilesView = OverlappingPetProfilesView()
    
    // MARK: - Initialize
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setup()
        configureUI()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        contentView.layer.shadowPath = UIBezierPath(
            roundedRect: contentView.bounds,
            cornerRadius: contentView.layer.cornerRadius
        ).cgPath
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        caseNumberLabel.text = nil
        dateLabel.text = nil
        infoLabel.text = nil
        selectedStateImageView.image = nil
        secretStateImageView.image = nil
        contentView.gestureRecognizers?.removeAll()
        petProfilesView.clear()
        self.disposeBag = DisposeBag()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

extension ArchiveCell {
    
    func settingCell(data: WalkResultToList) {
        self.dateLabel.text = data.date
        self.caseNumberLabel.text = String(format: SDLiteral.ArchiveView.InvLog.caseNumber, data.caseNumber)
        self.infoLabel.text = String(format: SDLiteral.ArchiveView.InvLog.infoLabel,
                                     data.distance,
                                     data.duration,
                                     data.steps)
        
        petProfilesView.setProfiles(data.petProfile)
    }

    func settingCell(data: ClueToList) {
        dateLabel.text = data.date
        caseNumberLabel.text = String(format: SDLiteral.ArchiveView.Clue.caseNumber, data.caseNumber)
        infoLabel.text = data.clue.content
        petProfilesView.setProfiles(data.petProfile)
        secretStateImageView.isHidden = false
        secretStateImageView.image = data.clue.isSecret ? .stateLock : .stateUnlock
    }

    func bind(isSelectMode: Driver<Bool>) {
        isSelectMode
            .drive(onNext: { [weak self] in self?.toggleSelectMode(selectable: $0) })
            .disposed(by: disposeBag)
    }
    
    private func toggleSelectMode(selectable: Bool) {
        self.selectedStateImageView.isHidden = !selectable
        
        selectable
        ? contentView.gestureRecognizers?.removeAll()
        : contentView.addGestureRecognizer(tap)
    }
    
    private func setup() {
        [
            caseNumberLabel,
            dateLabel
        ].forEach { caseAndDateStackView.addArrangedSubview($0) }
        
        [
            symbolImageView,
            infoLabel
        ].forEach { infoStackView.addArrangedSubview($0) }
        
        [
            caseAndDateStackView,
            infoStackView,
            petProfilesView
        ].forEach { totalstackView.addArrangedSubview($0) }
        
        contentView.addSubviews([
            totalstackView,
            selectedStateImageView,
            secretStateImageView
        ])
        
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        
        // MARK: - contentView shadow
        contentView.layer.shadowOffset = .init(width: 0, height: 0)
        contentView.layer.shadowColor = UIColor.black.withAlphaComponent(0.06).cgColor
        contentView.layer.shadowOpacity = 1.0
        contentView.layer.shadowRadius = 3.0 // 기본 값
        
        totalstackView.axis = .vertical
        totalstackView.spacing = 8
        totalstackView.alignment = .leading
        
        caseAndDateStackView.axis = .vertical
        caseAndDateStackView.spacing = 2
        caseAndDateStackView.alignment = .leading
        
        infoStackView.axis = .horizontal
        infoStackView.spacing = 3
        infoStackView.alignment = .center
        
        caseNumberLabel.font = .title5
        caseNumberLabel.textColor = .gray500
        
        dateLabel.font = .body4
        dateLabel.textColor = .textPrimary
        
        symbolImageView.contentMode = .scaleAspectFit
        symbolImageView.image = UIImage(systemName: "pawprint.fill")
        symbolImageView.tintColor = .keycolorPrimary2
        
        infoLabel.font = .body1
        infoLabel.textColor = .gray700
        
        selectedStateImageView.image = UIImage(systemName: "circle")?
            .withTintColor(.gray200, renderingMode: .alwaysOriginal)
        selectedStateImageView.contentMode = .scaleAspectFit
        selectedStateImageView.isHidden = true
        
        secretStateImageView.contentMode = .scaleAspectFit
        secretStateImageView.isHidden = true
    }
    
    private func configureUI() {
        totalstackView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(16)
        }
        
        symbolImageView.snp.makeConstraints { $0.size.equalTo(16) }
        
        selectedStateImageView.snp.makeConstraints {
            $0.top.trailing.equalToSuperview().inset(10)
        }
        
        secretStateImageView.snp.makeConstraints {
            $0.bottom.trailing.equalToSuperview().inset(4)
        }
    }
    
}

extension ArchiveCell {
    fileprivate var cellTap: ControlEvent<Void> {
        ControlEvent(
            events: self.tap.rx.event
                .filter { $0.state == .ended }
                .map { _ in () }
        )
    }
}

extension Reactive where Base: ArchiveCell {
    var cellTap: ControlEvent<Void> {
        base.cellTap
    }
}
