//
//  Manga.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/4/26.
//

import Foundation

// Hashable to conform to UICollectionViewDiffableDataSource's ItemIdentifierType
struct Manga: nonisolated Hashable {
    let id: UUID
    var title: String
}
