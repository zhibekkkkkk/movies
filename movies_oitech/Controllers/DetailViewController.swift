//
//  DetailViewController.swift
//  movies_oitech
//
//  Created by Zhibek Yessilzhan on 15.01.2026.
//

import UIKit

final class DetailViewController: UIViewController {
    
    private let detailView = DetailView()
    private let imdbID: String
    private let fallbackMovie: Movie?
    
    private var loadedActors: [Actor] = []
    
    init(imdbID: String, fallbackMovie: Movie? = nil) {
        self.imdbID = imdbID
        self.fallbackMovie = fallbackMovie
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    override func loadView() { view = detailView }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.tintColor = .white
        detailView.actorsButton.addTarget(self, action: #selector(didTapAllActors), for: .touchUpInside)
        
        if let fallbackMovie {
            detailView.update(with: fallbackMovie)
        }
        loadMovie()
        
    }
    private func loadMovie() {
        Task { [weak self] in
            do {
                let movie = try await NetworkManager.shared.fetchMovieDetails(imdbID: imdbID)
                self?.detailView.update(with: movie)
                loadedActors = movie.stars ?? []
            } catch {
                print(error)
            }
        }
    }
    @objc private func didTapAllActors() {
        let vc = ActorsViewController(actors: loadedActors)
        navigationController?.pushViewController(vc, animated: true)
    }
}
