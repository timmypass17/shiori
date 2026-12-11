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
                    lastReadChapter {
                        id
                        name
                        chapterNumber
                        scanlator
                        uploadDate
                        isDownloaded
                        isBookmarked
                        sourceOrder
                        lastPageRead
                    }
                    firstUnreadChapter {
                        id
                        name
                        chapterNumber
                        scanlator
                        uploadDate
                        isDownloaded
                        isBookmarked
                        sourceOrder
                        lastPageRead
                    }
                }
            }
        }
        """

    static let fetchMangaAndChapters =
        """
        mutation FetchMangaAndChapters($input: FetchMangaAndChaptersInput!) {
            fetchMangaAndChapters(input: $input) {
                manga {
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
                    lastReadChapter {
                        id
                        name
                        chapterNumber
                        scanlator
                        uploadDate
                        isDownloaded
                        isBookmarked
                        sourceOrder
                        lastPageRead
                    }
                    firstUnreadChapter {
                        id
                        name
                        chapterNumber
                        scanlator
                        uploadDate
                        isDownloaded
                        isBookmarked
                        sourceOrder
                        lastPageRead
                    }
                }
                chapters {
                    id
                    name
                    chapterNumber
                    scanlator
                    uploadDate
                    isDownloaded
                    isBookmarked
                    sourceOrder
                    lastPageRead
                    # pageCount
                    # url
                }
            }
        }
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
}
