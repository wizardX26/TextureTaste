//
//  Model.swift
//  AsyncDisplayKitDemo
//
//  Created by wizard.os25 on 23/4/26.
//

import Foundation

struct ProductResponse: Codable {
    let products: [Product]
}

struct Product: Codable {
    let id: Int
    let title: String
    let description: String
    let price: Double
    let images: [String]
    let thumbnail: String
}
