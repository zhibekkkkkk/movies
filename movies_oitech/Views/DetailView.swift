//
//  DetailView.swift
//  movies_oitech
//
//  Created by Zhibek Yessilzhan on 15.01.2026.
//

import UIKit

final class DetailView: UIScrollView {
    private let backgroundView = GradientView()
    let poster = UIImageView()
    let titleLabel = UILabel()
    let ratingLabel = UILabel()
    let yearGenresLabel = UILabel()
    
    private let descriptionStack = UIStackView()
    let descriptionLabel = UILabel()
    private let toggleButton = UIButton(type: .system)
    private var isExpanded = false
    
    private let actorsHeader = UIStackView()
    private let actorsTitleLabel = UILabel()
    let actorsButton = UIButton(type: .system)
    
    private var actors: [Actor] = []
    
    private lazy var actorsCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.isScrollEnabled = false
        cv.dataSource = self
        cv.delegate = self
        cv.register(ActorCell.self, forCellWithReuseIdentifier: ActorCell.reuseID)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    private let content = UIStackView()
    private var actorsHeightConstraint: NSLayoutConstraint?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    func update(with movie: Movie) {
        titleLabel.text = movie.title
        ratingLabel.text = movie.rating != nil ? "⭐️ \(movie.rating!) • \(String(describing: movie.runtimeMinutes ?? 0)) min" : nil
        
        if let year = movie.year, let genres = movie.genres {
            yearGenresLabel.text = "\(year) • \(genres.joined(separator: ", "))"
        } else {
            yearGenresLabel.text = movie.year
        }
        
        descriptionLabel.text = movie.description
        updateDescriptionToggle()
        
        if let posterUrl = movie.poster, let url = URL(string: posterUrl) {
            loadImage(from: url)
        } else {
            poster.image = nil
        }
        setActors(movie.stars ?? [])
    }
    func setActors(_ newActors: [Actor]) {
        actors = Array(newActors.prefix(6))
        actorsCollectionView.reloadData()
        
        let rows = Int(ceil(Double(actors.count) / 2.0))
        let itemHeight: CGFloat = 64
        let spacing: CGFloat = 16
        let sectionTopBottomPadding: CGFloat = 0
        
        let total = CGFloat(rows) * itemHeight
        + CGFloat(max(0, rows - 1)) * spacing
        + sectionTopBottomPadding
        
        actorsHeightConstraint?.constant = total
        layoutIfNeeded()
    }
    private func updateDescriptionToggle() {
        guard let text = descriptionLabel.text, !text.isEmpty else {
            toggleButton.isHidden = true
            return
        }
        
        let needsToggle = descriptionNeedsToggle(for: text, lines: 3)
        toggleButton.isHidden = !needsToggle
        
        if !needsToggle {
            isExpanded = false
            descriptionLabel.numberOfLines = 0
            descriptionLabel.numberOfLines = 3
        }
    }
    private func descriptionNeedsToggle(for text: String, lines: Int) -> Bool {
        let width = content.bounds.width
        if width <= 0 { return true }
        
        let maxHeight = descriptionLabel.font.lineHeight * CGFloat(lines)
        let target = CGSize(width: width, height: .greatestFiniteMagnitude)
        let rect = (text as NSString).boundingRect(
            with: target,
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: descriptionLabel.font as Any],
            context: nil
        )
        return rect.height > maxHeight + 1
    }
    
    @objc private func toggleDescription() {
        isExpanded.toggle()
        descriptionLabel.numberOfLines = isExpanded ? 0 : 3
        toggleButton.setTitle(isExpanded ? "Hide" : "More", for: .normal)
        
        UIView.animate(withDuration: 0.2) { [weak self] in
            self?.layoutIfNeeded()
        }
    }
    private func loadImage(from url: URL) {
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data else { return }
            DispatchQueue.main.async {
                self?.poster.image = UIImage(data: data)
            }
        }.resume()
    }
    private func setup() {
        addSubview(backgroundView)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        poster.contentMode = .scaleAspectFill
        poster.clipsToBounds = true
        poster.heightAnchor.constraint(equalToConstant: 320).isActive = true
        
        titleLabel.font = .boldSystemFont(ofSize: 22)
        titleLabel.textColor = .white
        
        ratingLabel.textColor = .white
        
        yearGenresLabel.textColor = .lightGray
        yearGenresLabel.font = .systemFont(ofSize: 14)
        
        descriptionLabel.numberOfLines = 3
        descriptionLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        descriptionLabel.textColor = .white
        
        toggleButton.setTitle("More", for: .normal)
        toggleButton.setTitleColor(.gray, for: .normal)
        toggleButton.addTarget(self, action: #selector(toggleDescription), for: .touchUpInside)
        
        descriptionStack.axis = .vertical
        descriptionStack.spacing = 8
        descriptionStack.addArrangedSubview(descriptionLabel)
        descriptionStack.addArrangedSubview(toggleButton)
        
        actorsHeader.axis = .horizontal
        actorsHeader.alignment = .center
        actorsHeader.distribution = .equalSpacing
        
        actorsTitleLabel.text = "Actors"
        actorsTitleLabel.textColor = .white
        actorsTitleLabel.font = .boldSystemFont(ofSize: 22)
        
        actorsButton.setTitle("All", for: .normal)
        actorsButton.setTitleColor(.gray, for: .normal)
        
        actorsHeader.addArrangedSubview(actorsTitleLabel)
        actorsHeader.addArrangedSubview(actorsButton)
        
        
        content.axis = .vertical
        content.spacing = 12
        
        [poster, titleLabel, ratingLabel, yearGenresLabel,
         descriptionStack, actorsHeader, actorsCollectionView].forEach {
            content.addArrangedSubview($0)
        }
        
        addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        actorsHeightConstraint = actorsCollectionView.heightAnchor.constraint(equalToConstant: 0)
        actorsHeightConstraint?.isActive = true
        NSLayoutConstraint.activate([
            backgroundView.topAnchor.constraint(equalTo: frameLayoutGuide.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: frameLayoutGuide.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: frameLayoutGuide.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: frameLayoutGuide.bottomAnchor),
            
            content.topAnchor.constraint(equalTo: contentLayoutGuide.topAnchor),
            content.leadingAnchor.constraint(equalTo: frameLayoutGuide.leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: frameLayoutGuide.trailingAnchor, constant: -16),
            content.bottomAnchor.constraint(equalTo: contentLayoutGuide.bottomAnchor)
        ])
    }
    
}

extension DetailView: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        actors.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ActorCell.reuseID, for: indexPath) as! ActorCell
        cell.configure(with: actors[indexPath.item])
        return cell
    }
}

extension DetailView: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let totalSpacing: CGFloat = 16
        let width = (collectionView.bounds.width - totalSpacing) / 2.0
        return CGSize(width: width, height: 64)
    }
}

