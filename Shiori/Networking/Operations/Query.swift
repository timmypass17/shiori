//
//  Query.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/7/26.
//

import Foundation

enum Query {
    static let sources =
        """
        query GetSources($condition: SourceConditionInput!) {
            sources(condition: $condition) {
                nodes {
                    id
                    name
                    lang
                    displayName
                    iconUrl
                }
            }
        }
        """

    static let manga =
        """
        query Manga($id: Int!) {
            manga(id: $id) {
                id
                title
                author
                description
                url
                sourceId
                chapters {
                    nodes {
                        id
                    }
                }
            }
        }
        """

    static let extensionStores =
    """
        query {
            extensionStores {
                nodes {
                    name
                    indexUrl
                }
            }
        }
    """

    static let extensions =
    """
    query {
        extensions {
            nodes {
                name
                pkgName
                lang
                versionName
                iconUrl
                isInstalled
                hasUpdate
            }
        }
    }
    """

    static let mangas =
    """
    query GetLibraryMangas(
        $first: Int!
        $after: Cursor
        $condition: MangaConditionInput
        $filter: MangaFilterInput
        $order: [MangaOrderInput!]
    ) {
        mangas(
            condition: $condition
            filter: $filter
            first: $first
            after: $after
            order: $order
        ) {
            nodes {
                id
                title
                thumbnailUrl
                inLibrary
                unreadCount
            }
            pageInfo {
                hasNextPage
                endCursor
            }
            totalCount
        }
    }
    """
}
