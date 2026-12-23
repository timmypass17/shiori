//
//  Mutation.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/6/26.
//

import Foundation

enum Mutation {

    static let addExtensionStore =
        """
        mutation AddExtensionStore($input: AddExtensionStoreInput!) {
            addExtensionStore(input: $input) {
                extensionStore {
                    name
                    indexUrl
                }
            }
        }
        """

    static let fetchExtensions =
        """
        mutation {
            fetchExtensions(input: {}) {
                extensions {
                    name
                    pkgName
                    lang
                    versionName
                    iconUrl
                    isInstalled
                    hasUpdate
                }

                extensionStores {
                    name
                    indexUrl
                }
            }
        }
        """

    static let updateExtension =
        """
        mutation UpdateExtension($input: UpdateExtensionInput!) {
            updateExtension(input: $input) {
                extension {
                    name
                    lang
                    versionName
                    iconUrl
                    isInstalled
                }
            }
        }
        """

    static let fetchSourceManga =
        """
        mutation FetchSourceManga($input: FetchSourceMangaInput!) {
            fetchSourceManga(input: $input) {
                hasNextPage
                mangas {
                    id
                    title
                    thumbnailUrl
                    inLibrary
                    unreadCount

                    lastReadChapter {
                        ...ChapterFields
                    }
                    firstUnreadChapter {
                        ...ChapterFields
                    }
                }
            }
        }
        
        \(GraphQLFragments.chapterFields)
        """

    static let fetchMangaAndChapters = """
        mutation FetchMangaAndChapters($input: FetchMangaAndChaptersInput!) {
            fetchMangaAndChapters(input: $input) {
                manga {
                    ...MangaFields

                    lastReadChapter {
                        ...ChapterFields
                    }

                    firstUnreadChapter {
                        ...ChapterFields
                    }
                }

                chapters {
                    ...ChapterFields
                }
            }
        }

        \(GraphQLFragments.mangaFields)
        \(GraphQLFragments.chapterFields)
        """

    static let removeExtensionStore =
    """
    mutation RemoveExtensionStore($input: RemoveExtensionStoreInput!) {
        removeExtensionStore(input: $input) {
            extensionStore {
                name
                indexUrl
            }
        }
    }
    """

    static let fetchChapterPages =
    """
    mutation FetchChapterPages($input: FetchChapterPagesInput!) {
        fetchChapterPages(input: $input) {
            pages
            chapter {
                ...ChapterFields
            }
        }
    }
    
    \(GraphQLFragments.chapterFields)
    """

    static let updateManga =
    """
    mutation updateManga($input: UpdateMangaInput!) {
        updateManga(input: $input) {
            manga {
                ...MangaSummaryFields
            }
        }
    }
    
    \(GraphQLFragments.mangaSummaryFields)
    """
}

enum GraphQLFragments {
    static let mangaFields = """
        fragment MangaFields on MangaType {
            id
            title
            author
            artist
            url
            sourceId
            description
            genre
            thumbnailUrl
            inLibrary
            lastFetchedAt
            realUrl
            status
        }
        """

    static let chapterFields = """
        fragment ChapterFields on ChapterType {
            id
            name
            chapterNumber
            scanlator
            uploadDate
            isDownloaded
            isBookmarked
            isRead
            sourceOrder
            lastPageRead
        }
        """

    static let mangaSummaryFields = """
        fragment MangaSummaryFields on MangaType {
            id
            title
            thumbnailUrl
            inLibrary
            unreadCount
        }
        """
}
