//
//  NetworkManager.swift
//  movies_oitech
//
//  Created by Zhibek Yessilzhan on 15.01.2026.
//

import Foundation

final class NetworkManager {
    
    static let shared = NetworkManager()
    private init() {}
    
    private let apiKey = "9fb5246c6dmsh84c200cb749f63ep1bc2b9jsnfe259d653d3f"
    private let apiHost = "imdb236.p.rapidapi.com"
    
    private enum Endpoint {
        static let base = "https://imdb236.p.rapidapi.com/api/imdb"
        static let mostPopularMovies = base + "/most-popular-movies"
        static func titleDetails(imdbID: String) -> String { base + "/\(imdbID)" }
    }
    
    func fetchMostPopularMovies() async throws -> [Movie] {
        let json = try await request(urlString: Endpoint.mostPopularMovies)
        if let array = json as? [NSDictionary] {
            return array.map(Movie.init)
        }
        if let dict = json as? NSDictionary,
           let array = dict["results"] as? [NSDictionary] {
            return array.map(Movie.init)
        }
        throw URLError(.cannotParseResponse)
    }
    
    func fetchMovieDetails(imdbID: String) async throws -> Movie {
        let json = try await request(
            urlString: Endpoint.titleDetails(imdbID: imdbID)
        )
        guard let dict = json as? NSDictionary else {
            throw URLError(.cannotParseResponse)
        }
        return Movie(dict: dict)
    }
    
    
    // MARK: - Request
    
    private func request(urlString: String) async throws -> Any {
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "x-rapidapi-key")
        request.setValue(apiHost, forHTTPHeaderField: "x-rapidapi-host")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? "nil"
            throw NSError(
                domain: "HTTPError",
                code: httpResponse.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "HTTP \(httpResponse.statusCode). Body: \(body.prefix(250))"
                ]
            )
        }
        
        do {
            return try JSONSerialization.jsonObject(with: data, options: [])
        } catch {
            throw error
        }
    }
    
}
