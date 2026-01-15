//
//  TrendingViewController.swift
//  movies_oitech
//
//  Created by Zhibek Yessilzhan on 15.01.2026.
//

import UIKit

final class ContentViewController: UIViewController {
    
    private let contentView = ContentView()
    
    override func loadView() {
        view = contentView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        contentView.delegate = self
        loadMovies()
    }
    
    private func loadMovies() {
        Task { [weak self] in
            do {
                let movies = try await NetworkManager.shared.fetchMostPopularMovies()
                await MainActor.run {
                    self?.contentView.update(movies: movies)
                }
            } catch {
                print("fetch error:", error)
            }
        }
    }
}

extension ContentViewController: MoviesGridViewDelegate {
    func didSelect(movie: Movie) {
        let vc = DetailViewController(imdbID: movie.id, fallbackMovie: movie)
        navigationController?.pushViewController(vc, animated: true)
    }
}
