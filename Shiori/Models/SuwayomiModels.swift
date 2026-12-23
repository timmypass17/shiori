//
//  ExtensionStoreModels.swift
//  Shiori
//
//  Created by Timmy Nguyen on 12/6/26.
//

import Foundation

// nonisolated means the type isn't isolated to an actor.
// nonisolated prevents types from inheriting the default MainActor isolation.
// - Use nonisolated for types that don't require MainActor isolation, such as API models, DTOs, and pure data structures.
// - no need to call await for accessing field

nonisolated struct AddExtensionStoreVariables: Encodable {
    let input: Input

    struct Input: Encodable {
        let indexUrl: String
    }
}

nonisolated struct AddExtensionStoreData: Decodable {
    let addExtensionStore: AddExtensionStorePayload
}

nonisolated struct AddExtensionStorePayload: Decodable {
    let extensionStore: ExtensionStoreType
}

// e.g. Keiyoushi
nonisolated struct ExtensionStoreType: Decodable {
    let name: String
    let indexUrl: String
}

nonisolated struct FetchExtensionsData: Decodable {
    let fetchExtensions: FetchExtensionsPayload
}

nonisolated struct FetchExtensionsPayload: Decodable {
    let extensionStores: [ExtensionStoreType]
    let extensions: [ExtensionType]
}

// e.g. WeebCetnral, Mangadex
nonisolated struct ExtensionType: Decodable, Hashable {
    let name: String
    let lang: String
    let versionName: String
    let iconUrl: String
    let isInstalled: Bool
}

nonisolated struct UpdateExtensionVariables: Encodable, Sendable {
    let input: Input

    struct Input: Encodable, Sendable {
        let id: String
        let patch: UpdateExtensionPatchInput
    }

    struct UpdateExtensionPatchInput: Encodable, Sendable {
        let install: Bool?
        let uninstall: Bool?
        let update: Bool?

        init(
            install: Bool? = nil,
            uninstall: Bool? = nil,
            update: Bool? = nil
        ) {
            self.install = install
            self.uninstall = uninstall
            self.update = update
        }
    }
}

nonisolated struct UpdateExtensionData: Decodable {
    let updateExtension: UpdateExtensionPayload
}

nonisolated struct UpdateExtensionPayload: Decodable {
    let `extension`: ExtensionType
}

nonisolated struct SourcesVariables: Encodable {
    let condition: SourceConditionInput

    struct SourceConditionInput: Encodable {
        let lang: String
    }
}

protocol NodeList/*<Node>*/: Decodable {
    associatedtype Node: Decodable
    var nodes: [Node] { get }
}

nonisolated struct SourceNodeList: NodeList {
    typealias Node = SourceType

    let nodes: [SourceType]
}

nonisolated struct SourceType: Decodable, Hashable {
    let id: String
    let name: String
    let lang: String
    let displayName: String
    let iconUrl: String
}

nonisolated struct SourcesData: Decodable {
    let sources: SourceNodeList
}

enum FetchSourceMangaType: String, Encodable     {
    case search = "SEARCH"
    case popular = "POPULAR"
    case latest = "LATEST"
}

nonisolated struct FetchSourceMangaVariables: Encodable {

    let input: FetchSourceMangaInput

    nonisolated struct FetchSourceMangaInput: Encodable {
        let source: String
        let type: FetchSourceMangaType
        let query: String?
        let page: Int
    }
}

nonisolated struct FetchSourceMangaData: Decodable {
    let fetchSourceManga: FetchSourceMangaPayload
}

nonisolated struct FetchSourceMangaPayload: Decodable {
//    let mangas: [MangaType]
    let mangas: [MangaSummary]
    let hasNextPage: Bool
}

enum MangaStatus: String, Decodable {
    case unknown = "UNKNOWN"
    case ongoing = "ONGOING"
    case completed = "COMPLETED"
    case licensed = "LICENSED"
    case publishing_finished = "PUBLISHING_FINISHED"
    case cancelled = "CANCELLED"
    case on_hiatus = "ON_HIATUS"
}

protocol MangaDisplayable: Hashable {
    var id: Int { get }
    var title: String { get }
    var thumbnailUrl: String? { get }
    var unreadCount: Int { get }
}

nonisolated struct MangaType: Decodable, Hashable {
    let id: Int
    let title: String
    let author: String?
    let artist: String?
    let description: String?
    let genre: [String]
    let thumbnailUrl: String?
    let url: String
    let sourceId: String
    var inLibrary: Bool
    let lastFetchedAt: String? // "1796867765"
    let realUrl: String?
    let status: MangaStatus
    let lastReadChapter: ChapterType?
    let firstUnreadChapter: ChapterType?
}

nonisolated struct FetchMangaAndChaptersVariables: Encodable {
    let input: FetchMangaAndChaptersInput

    nonisolated struct FetchMangaAndChaptersInput: Encodable {
        let id: Int
        let fetchManga: Bool
        let fetchChapters: Bool
    }
}

nonisolated struct FetchMangaAndChapterData: Decodable {
    let fetchMangaAndChapters: FetchMangaAndChaptersPayload
}

nonisolated struct FetchMangaAndChaptersPayload: Decodable {
    let manga: MangaType
    let chapters: [ChapterType]
}

nonisolated struct ChapterType: Decodable, Hashable {
    let id: Int
    let name: String
    let chapterNumber: Float
    let scanlator: String?
    let uploadDate: String  // "1725728655717"
    let isDownloaded: Bool
    let isBookmarked: Bool
    let isRead: Bool
    let sourceOrder: Int
    let lastPageRead: Int
}

nonisolated struct MangaVariables: Encodable {
    let id: Int
}

nonisolated struct MangaData: Decodable {
    let manga: MangaType
}

nonisolated struct ExtensionStoreData: Decodable {
    let extensionStores: ExtensionStoreNodeList
}

nonisolated struct ExtensionStoreNodeList: NodeList {
    typealias Node = ExtensionStoreType
    let nodes: [ExtensionStoreType]
}

nonisolated struct RemoveExtensionStoreVariables: Encodable {
    let input: RemoveExtensionStoreInput

    nonisolated struct RemoveExtensionStoreInput: Encodable {
        let indexUrl: String
    }
}

nonisolated struct RemoveExtensionStoreData: Decodable {
    let removeExtensionStore: RemoveExtensionStorePayload
}

nonisolated struct RemoveExtensionStorePayload: Decodable {
    let extensionStore: ExtensionStoreType
}


nonisolated struct ExtensionsData: Decodable {
    let extensions: ExtensionsPayload
}

nonisolated struct ExtensionsPayload: NodeList {
    typealias Node = ExtensionType
    let nodes: [ExtensionType]
}

nonisolated struct FetchChapterPagesVariables: Encodable {
    let input: Input

    struct Input: Encodable {
        let chapterId: Int
    }
}

nonisolated struct FetchChapterPagesData: Decodable {
    let fetchChapterPages: FetchChapterPagesPayload
}

nonisolated struct FetchChapterPagesPayload: Decodable {
    let pages: [String]
    let chapter: ChapterType
}

// Simple matching (i.e. exact matching)
nonisolated struct MangaConditionInput: Encodable {
    let inLibrary: Bool
}

// Advanced matching (e.g. can use logical operators, more complex filtering)
nonisolated struct MangaFilterInput: Encodable {
    let title: StringFilterInput?
}

nonisolated struct StringFilterInput: Encodable {
    let includesInsensitive: String?
}

nonisolated struct BooleanFilterInput: Encodable {
    let equalTo: Bool?
}

nonisolated struct MangaOrderInput: Encodable {
    let by: MangaOrderBy
    let byType: SortOrder?
}

enum MangaOrderBy: String, Encodable {
    case id = "ID"
    case title = "TITLE"
    case in_library_at = "IN_LIBRARY_AT"
    case last_fetched_at = "LAST_FETCHED_AT"
}

enum SortOrder: String, Encodable {
    case asc = "ASC"
    case desc = "DESC"
    case asc_nulls_first = "ASC_NULLS_FIRST"
    case desc_nulls_first = "DESC_NULLS_FIRST"
    case asc_nulls_last = "ASC_NULLS_LAST"
    case desc_nulls_last = "DESC_NULLS_LAST"
}

nonisolated struct GetLibraryMangasVariables: Encodable {
    let first: Int
    let after: String?
    let condition: MangaConditionInput?
    let filter: MangaFilterInput?
    let order: [MangaOrderInput]?
}

nonisolated struct GetLibraryMangasData: Decodable {
    let mangas: MangaSummaryNodeList
}

nonisolated struct MangaSummaryNodeList: NodeList {
    let nodes: [MangaSummary]
    let pageInfo: PageInfo
}

// subset of MangaType
nonisolated struct MangaSummary: Identifiable, Decodable, MangaDisplayable {
    let id: Int
    let title: String
    let thumbnailUrl: String?
    let inLibrary: Bool
    let unreadCount: Int

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

nonisolated struct PageInfo: Decodable {
    let hasNextPage: Bool
    let endCursor: String?
}

nonisolated struct UpdateMangaVariables: Encodable {
    let input: UpdateMangaInput
}

nonisolated struct UpdateMangaInput: Encodable {
    let id: Int
    let patch: UpdateMangaPatchInput
}

nonisolated struct UpdateMangaPatchInput: Encodable {
    let inLibrary: Bool
}

nonisolated struct UpdateMangaData: Decodable {
    let updateManga: UpdateMangaPayload
}

nonisolated struct UpdateMangaPayload: Decodable {
    let manga: MangaSummary
}
