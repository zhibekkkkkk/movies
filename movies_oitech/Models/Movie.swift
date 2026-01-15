//
//  Movie.swift
//  movies_oitech
//
//  Created by Zhibek Yessilzhan on 15.01.2026.
//

import UIKit

struct Movie: Hashable {
    let id: String
    let title: String
    let year: String?
    let description: String?
    let genres: [String]?
    let stars: [Actor]?
    let poster: String?
    let rating: String?
    let runtimeMinutes: Int?
    
    init(dict: NSDictionary) {
        self.id =
        dict["id"] as? String ??
        dict["imdb_id"] as? String ??
        ""
        self.title =
        dict["primaryTitle"] as? String ??
        dict["originalTitle"] as? String ??
        dict["title"] as? String ??
        "Unknown"
        if let startYear = dict["startYear"] as? Int {
            self.year = String(startYear)
        } else {
            self.year = dict["year"] as? String
        }
        self.description = dict["description"] as? String
        self.genres = dict["genres"] as? [String]
        self.poster =
        dict["primaryImage"] as? String ??
        dict["poster"] as? String
        if let avg = dict["averageRating"] as? Double {
            self.rating = String(avg)
        } else {
            self.rating = dict["rating"] as? String
        }
        if let cast = dict["cast"] as? [NSDictionary] {
            self.stars = cast.map {Actor(dict: $0)}
        } else {
            self.stars = nil
        }
        self.runtimeMinutes = dict["runtimeMinutes"] as? Int
    }
}

struct Actor: Hashable {
    let id: String
    let fullName: String
    let primaryImage: String?
    init(dict: NSDictionary) {
        self.id = dict["id"] as? String ?? ""
        self.fullName = dict["fullName"] as? String ?? ""
        self.primaryImage = dict["primaryImage"] as? String
    }
}
